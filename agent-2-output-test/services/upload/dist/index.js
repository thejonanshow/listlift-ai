"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = __importDefault(require("express"));
const multer_1 = __importDefault(require("multer"));
const cloudinary_1 = require("cloudinary");
const sharp_1 = __importDefault(require("sharp"));
const pg_1 = require("pg");
const imagekit_1 = require("./storage/imagekit");
// import { Product } from '@listlift/shared-types'; // TODO: Fix package reference
const app = (0, express_1.default)();
const port = process.env.PORT || 3001;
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
cloudinary_1.v2.config({
    cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
    api_key: process.env.CLOUDINARY_API_KEY,
    api_secret: process.env.CLOUDINARY_API_SECRET,
});
// Initialize PostgreSQL pool
const pool = new pg_1.Pool({
    user: process.env.DB_USER,
    host: process.env.DB_HOST,
    database: process.env.DB_NAME,
    password: process.env.DB_PASSWORD,
    port: parseInt(process.env.DB_PORT || '5432'),
});
// Initialize Multer with memory storage
const storage = multer_1.default.memoryStorage();
const upload = (0, multer_1.default)({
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
async function processImage(imageBuffer) {
    const thumbnail = await (0, sharp_1.default)(imageBuffer)
        .resize(300, 300)
        .toFormat('jpeg')
        .toBuffer();
    return thumbnail;
}
// Upload endpoint
app.post('/upload', upload.single('image'), async (req, res) => {
    try {
        if (!req.file) {
            return res.status(400).json({ message: 'No file uploaded' });
        }
        const imageBuffer = req.file.buffer;
        const thumbnail = await processImage(imageBuffer);
        let imageUrl;
        let provider;
        // Try Cloudinary first, fallback to ImageKit
        try {
            if (process.env.CLOUDINARY_CLOUD_NAME) {
                const result = await cloudinary_1.v2.uploader.upload(`data:image/jpeg;base64,${thumbnail.toString('base64')}`, {
                    folder: 'listlift/thumbnails',
                });
                imageUrl = result.secure_url;
                provider = 'cloudinary';
            }
            else {
                throw new Error('Cloudinary not configured');
            }
        }
        catch (cloudinaryError) {
            console.warn('Cloudinary upload failed, trying ImageKit:', cloudinaryError);
            try {
                imageUrl = await (0, imagekit_1.uploadToImageKit)(thumbnail);
                provider = 'imagekit';
            }
            catch (imagekitError) {
                console.error('Both upload providers failed:', imagekitError);
                throw new Error('All upload providers failed');
            }
        }
        const productId = await createProductRecord(req.file.filename, imageUrl);
        res.json({
            productId,
            url: imageUrl,
            provider,
            success: true
        });
    }
    catch (error) {
        console.error('Upload error:', error);
        res.status(500).json({
            message: 'Failed to upload image',
            error: error instanceof Error ? error.message : 'Unknown error'
        });
    }
});
// Get image URLs endpoint
app.get('/images/:productId', async (req, res) => {
    try {
        const productId = req.params.productId;
        const product = await getProductRecord(productId);
        if (!product) {
            return res.status(404).json({ message: 'Product not found' });
        }
        res.json({ url: product.image_url });
    }
    catch (error) {
        console.error('Get image error:', error);
        res.status(500).json({ message: 'Failed to retrieve image URL' });
    }
});
// Health check endpoint
app.get('/health', (req, res) => {
    res.json({ status: 'healthy' });
});
// Create product record function
async function createProductRecord(imageName, imageUrl) {
    try {
        const result = await pool.query('INSERT INTO products (image_url, status) VALUES ($1, $2) RETURNING id', [imageUrl, 'uploaded']);
        if (result.rows.length === 0) {
            throw new Error('Failed to create product record');
        }
        return result.rows[0].id;
    }
    catch (error) {
        console.error('Database error creating product:', error);
        throw new Error('Failed to save product to database');
    }
}
// Get product record function
async function getProductRecord(productId) {
    try {
        if (!productId || typeof productId !== 'string') {
            throw new Error('Invalid product ID');
        }
        const result = await pool.query('SELECT * FROM products WHERE id = $1', [productId]);
        return result.rows[0] || null;
    }
    catch (error) {
        console.error('Database error getting product:', error);
        throw new Error('Failed to retrieve product from database');
    }
}
app.listen(port, () => {
    console.log(`Server listening on port ${port}`);
});
//# sourceMappingURL=index.js.map