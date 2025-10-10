import express, { Request, Response } from 'express';
import multer from 'multer';
import { v2 as cloudinary } from 'cloudinary';
import sharp from 'sharp';
import { Pool } from 'pg';
import { uploadToImageKit } from './storage/imagekit';
import { AIAnalysisService } from './ai-analysis';
// import { Product } from '@listlift/shared-types'; // TODO: Fix package reference

const app = express();
const port = process.env.PORT || 3001;

// Enable CORS manually
app.use((req, res, next) => {
  res.header('Access-Control-Allow-Origin', '*');
  res.header('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  res.header('Access-Control-Allow-Headers', 'Origin, X-Requested-With, Content-Type, Accept, Authorization');

  if (req.method === 'OPTIONS') {
    res.sendStatus(200);
  } else {
    next();
  }
});

// Validate required environment variables
const requiredEnvVars = ['DB_USER', 'DB_HOST', 'DB_NAME', 'DB_PASSWORD'];
const missingEnvVars = requiredEnvVars.filter(envVar => !process.env[envVar]);

if (missingEnvVars.length > 0) {
  console.error('Missing required environment variables:', missingEnvVars);
  process.exit(1);
}

// Check if at least one storage provider is configured
const hasCloudinary = !!(process.env.CLOUDINARY_CLOUD_NAME && process.env.CLOUDINARY_API_KEY && process.env.CLOUDINARY_API_SECRET);
const hasImageKit = !!(process.env.IMAGEKIT_PUBLIC_KEY && process.env.IMAGEKIT_PRIVATE_KEY && process.env.IMAGEKIT_URL_ENDPOINT);

if (!hasCloudinary && !hasImageKit) {
  console.error('At least one storage provider (Cloudinary or ImageKit) must be configured');
  process.exit(1);
}

console.log('Storage providers configured:', {
  cloudinary: hasCloudinary,
  imagekit: hasImageKit
});

// Initialize Cloudinary
if (hasCloudinary) {
  cloudinary.config({
    cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
    api_key: process.env.CLOUDINARY_API_KEY,
    api_secret: process.env.CLOUDINARY_API_SECRET,
  });
}

// Initialize PostgreSQL pool
const pool = new Pool({
  user: process.env.DB_USER,
  host: process.env.DB_HOST,
  database: process.env.DB_NAME,
  password: process.env.DB_PASSWORD,
  port: parseInt(process.env.DB_PORT || '5432'),
});

// Initialize Multer with memory storage
const storage = multer.memoryStorage();
const upload = multer({
  storage: storage,
  limits: { fileSize: 10 * 1024 * 1024 }, // 10MB
  fileFilter(req, file, cb) {
    if (!file.originalname.match(/\.(jpg|jpeg|png|webp)$/)) {
      return cb(new Error('Only JPEG, PNG, and WebP files are allowed'));
    }
    cb(null, true);
  },
});

// Image processing function
async function processImage(imageBuffer: Buffer) {
  const thumbnail = await sharp(imageBuffer)
    .resize(300, 300)
    .toFormat('jpeg')
    .toBuffer();
  return thumbnail;
}

// Upload endpoint
app.post('/upload', upload.single('image'), async (req: Request, res: Response) => {
  try {
    if (!req.file) {
      return res.status(400).json({ message: 'No file uploaded' });
    }

    const imageBuffer = req.file.buffer;
    const thumbnail = await processImage(imageBuffer);

    let imageUrl: string;
    let provider: string;

    // Try Cloudinary first, fallback to ImageKit
    try {
      if (hasCloudinary) {
        const result = await cloudinary.uploader.upload(`data:image/jpeg;base64,${thumbnail.toString('base64')}`, {
          folder: 'listlift/thumbnails',
        });
        imageUrl = result.secure_url;
        provider = 'cloudinary';
      } else {
        throw new Error('Cloudinary not configured');
      }
    } catch (cloudinaryError) {
      console.warn('Cloudinary upload failed, trying ImageKit:', cloudinaryError);
      try {
        if (hasImageKit) {
          imageUrl = await uploadToImageKit(thumbnail);
          provider = 'imagekit';
        } else {
          throw new Error('ImageKit not configured');
        }
      } catch (imagekitError) {
        console.error('Both upload providers failed:', imagekitError);
        throw new Error('All upload providers failed');
      }
    }

    const productId = await createProductRecord(req.file.filename, imageUrl, req.file.size, req.file.mimetype);

    // Start AI analysis in the background
    analyzeProductAsync(productId, imageUrl).catch(error => {
      console.error('AI analysis failed:', error);
    });

    res.json({
      productId,
      url: imageUrl,
      provider,
      success: true
    });
  } catch (error) {
    console.error('Upload error:', error);
    res.status(500).json({
      message: 'Failed to upload image',
      error: error instanceof Error ? error.message : 'Unknown error'
    });
  }
});

// Get image URLs endpoint
app.get('/images/:productId', async (req: Request, res: Response) => {
  try {
    const productId = req.params.productId;
    const product = await getProductRecord(productId);
    if (!product) {
      return res.status(404).json({ message: 'Product not found' });
    }
    res.json({ url: product.image_url });
  } catch (error) {
    console.error('Get image error:', error);
    res.status(500).json({ message: 'Failed to retrieve image URL' });
  }
});

// Get all products endpoint
app.get('/products', async (req: Request, res: Response) => {
  try {
    const result = await pool.query('SELECT * FROM products ORDER BY created_at DESC');
    res.json({ products: result.rows });
  } catch (error) {
    console.error('Get products error:', error);
    res.status(500).json({ message: 'Failed to retrieve products' });
  }
});

// Trigger AI analysis for existing product
app.post('/analyze/:productId', async (req: Request, res: Response) => {
  try {
    const productId = req.params.productId;
    const product = await getProductRecord(productId);

    if (!product) {
      return res.status(404).json({ message: 'Product not found' });
    }

    // Start AI analysis
    analyzeProductAsync(productId, product.image_url).catch(error => {
      console.error('AI analysis failed:', error);
    });

    res.json({ message: 'AI analysis started', productId });
  } catch (error) {
    console.error('Trigger analysis error:', error);
    res.status(500).json({ message: 'Failed to start analysis' });
  }
});

// Health check endpoint
app.get('/health', (req: Request, res: Response) => {
  res.json({ status: 'healthy' });
});

// Create product record function
async function createProductRecord(imageName: string, imageUrl: string, fileSize: number, mimeType: string) {
  try {
    // Extract format from mime type
    const format = mimeType.split('/')[1] || 'unknown';

    const result = await pool.query(
      'INSERT INTO products (image_url, status, size, format) VALUES ($1, $2, $3, $4) RETURNING id',
      [imageUrl, 'uploaded', fileSize.toString(), format]
    );
    if (result.rows.length === 0) {
      throw new Error('Failed to create product record');
    }
    return result.rows[0].id;
  } catch (error) {
    console.error('Database error creating product:', error);
    throw new Error('Failed to save product to database');
  }
}

// Get product record function
async function getProductRecord(productId: string) {
  try {
    if (!productId || typeof productId !== 'string') {
      throw new Error('Invalid product ID');
    }

    const result = await pool.query('SELECT * FROM products WHERE id = $1', [productId]);
    return result.rows[0] || null;
  } catch (error) {
    console.error('Database error getting product:', error);
    throw new Error('Failed to retrieve product from database');
  }
}

// AI Analysis function using real Azure Computer Vision API
async function analyzeProductAsync(productId: string, imageUrl: string) {
  try {
    console.log(`Starting real AI analysis for product ${productId}`);

    // Update status to analyzing
    await pool.query('UPDATE products SET status = $1 WHERE id = $2', ['analyzing', productId]);

    // Initialize AI analysis service
    const aiService = new AIAnalysisService();

    // Perform real AI analysis
    const analysisResult = await aiService.analyzeImage(imageUrl);

    // Update product with real AI analysis results
    await pool.query(`
      UPDATE products SET
        title = $1,
        description = $2,
        brand = $3,
        category = $4,
        condition = $5,
        size = $6,
        color = $7,
        our_price = $8,
        pricing_guidance = $9,
        vision_labels = $10,
        vision_provider = $11,
        ai_raw_data = $12,
        status = 'ready',
        updated_at = NOW()
      WHERE id = $13
    `, [
      analysisResult.title,
      analysisResult.description,
      analysisResult.brand || null,
      analysisResult.category,
      analysisResult.condition,
      analysisResult.size || null,
      analysisResult.color || null,
      analysisResult.our_price,
      JSON.stringify(analysisResult.pricing_guidance),
      JSON.stringify(analysisResult.vision_labels),
      analysisResult.vision_provider,
      JSON.stringify(analysisResult.ai_raw_data),
      productId
    ]);

    console.log(`Real AI analysis completed for product ${productId}: ${analysisResult.title}`);
  } catch (error) {
    console.error(`AI analysis failed for product ${productId}:`, error);
    // Update status back to uploaded if analysis fails
    await pool.query('UPDATE products SET status = $1 WHERE id = $2', ['uploaded', productId]);
  }
}


app.listen(port, () => {
  console.log(`Server listening on port ${port}`);
});
