import express from 'express';
import cors from 'cors';
import multer from 'multer';
import { Server } from 'socket.io';
import http from 'http';
import { z } from 'zod';
import { config } from './config.js';
import { db } from './database.js';
import { uploadToCloudinary } from './services/storage.js';
import { analyzeProduct } from './services/ai.js';
import { usageRouter } from './routes/usage.js';
import { 
  validateBody, 
  validateParams, 
  updateProductSchema, 
  productIdSchema, 
  errorHandler,
  AppError 
} from './validation.js';
import { requireAuth, optionalAuth } from './middleware/auth.js';
import { uploadLimiter, apiLimiter } from './middleware/rateLimiter.js';

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: config.frontendUrl,
    methods: ['GET', 'POST']
  }
});

// Middleware
app.use(cors());
app.use(express.json());

// Apply general rate limiting to all API routes (except health check)
app.use(apiLimiter);

// File upload configuration
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { 
    fileSize: 10 * 1024 * 1024, // 10MB
    files: 1
  },
  fileFilter: (req, file, cb) => {
    if (!file.mimetype.startsWith('image/')) {
      return cb(new Error('Only image files are allowed'));
    }
    cb(null, true);
  }
});

/**
 * Validate image dimensions and format
 */
async function validateImage(buffer: Buffer): Promise<void> {
  const sharp = (await import('sharp')).default;
  
  try {
    const metadata = await sharp(buffer).metadata();
    
    // Check dimensions
    if (metadata.width && metadata.width > 5000) {
      throw new AppError(400, 'Image width exceeds maximum (5000px)');
    }
    
    if (metadata.height && metadata.height > 5000) {
      throw new AppError(400, 'Image height exceeds maximum (5000px)');
    }
    
    // Check format
    const allowedFormats = ['jpeg', 'jpg', 'png', 'webp', 'gif'];
    if (metadata.format && !allowedFormats.includes(metadata.format)) {
      throw new AppError(400, `Unsupported image format: ${metadata.format}`);
    }
    
  } catch (error) {
    if (error instanceof AppError) {
      throw error;
    }
    throw new AppError(400, 'Invalid or corrupted image file');
  }
}

// Health check
app.get('/health', async (req, res) => {
  const dbHealthy = await db.healthCheck();
  const poolStats = db.getPoolStats();
  
  const health = {
    status: dbHealthy ? 'ok' : 'degraded',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    services: {
      database: dbHealthy ? 'healthy' : 'unhealthy',
      storage: config.cloudinary.cloudName ? 'configured' : 'not configured',
      ai: config.anthropic.apiKey ? 'configured' : 'fallback mode'
    },
    database: {
      healthy: dbHealthy,
      pool: poolStats
    },
    memory: process.memoryUsage()
  };
  
  res.status(dbHealthy ? 200 : 503).json(health);
});

// Mount usage dashboard router
app.use(usageRouter);

// Root route - redirect to usage dashboard
app.get('/', (req, res) => {
  res.redirect('/usage');
});

// Upload endpoint
app.post('/upload', 
  uploadLimiter,
  optionalAuth,
  upload.single('image'), 
  async (req, res, next) => {
  try {
    if (!req.file) {
      throw new AppError(400, 'No image file provided');
    }

    console.log('📤 Uploading image...');
    
    // Validate image dimensions and format
    await validateImage(req.file.buffer);

    // Upload to Cloudinary
    const uploadResult = await uploadToCloudinary(req.file.buffer);

    // Create product record in database
    const product = await db.createProduct({
      image_url: uploadResult.secure_url,
      thumbnail_url: uploadResult.thumbnail_url,
      status: 'uploaded'
    });

    console.log('✅ Product created:', product.id);

    // Emit socket event for real-time updates
    io.emit('product:created', product);

    // Start async AI analysis (don't await)
    processProductAnalysis(product.id, uploadResult.secure_url).catch(console.error);

    res.json({
      success: true,
      product
    });
  } catch (error) {
    next(error);
  }
}
);

// Get all products
app.get('/products', async (req, res, next) => {
  try {
    const products = await db.getProducts();
    res.json({ success: true, products });
  } catch (error) {
    next(error);
  }
});

// Get single product
app.get('/products/:id', 
  validateParams(z.object({ id: productIdSchema })),
  async (req: any, res, next) => {
  try {
    const product = await db.getProduct(req.validatedParams.id);
    if (!product) {
      throw new AppError(404, 'Product not found');
    }
    res.json({ success: true, product });
  } catch (error) {
    next(error);
  }
});

// Update product
app.patch('/products/:id', 
  validateParams(z.object({ id: productIdSchema })),
  validateBody(updateProductSchema),
  async (req: any, res, next) => {
    try {
      const product = await db.updateProduct(req.validatedParams.id, req.validatedBody);
      if (!product) {
        throw new AppError(404, 'Product not found');
      }
      io.emit('product:updated', product);
      res.json({ success: true, product });
    } catch (error) {
      next(error);
    }
  }
);

// Delete product
app.delete('/products/:id', 
  validateParams(z.object({ id: productIdSchema })),
  async (req: any, res, next) => {
  try {
    await db.deleteProduct(req.validatedParams.id);
    io.emit('product:deleted', { id: req.validatedParams.id });
    res.json({ success: true });
  } catch (error) {
    next(error);
  }
});

/**
 * Process AI analysis for a product (runs async in background)
 * Includes timeout and proper error handling
 */
async function processProductAnalysis(productId: string, imageUrl: string) {
  const maxTimeout = 60000; // 60 seconds
  const startTime = Date.now();
  
  try {
    console.log('🔍 Starting AI analysis for product:', productId);

    // Update status to analyzing with timestamp
    await db.updateProduct(productId, { 
      status: 'analyzing',
      ai_raw_data: {
        analysis_started_at: new Date().toISOString()
      }
    });
    io.emit('product:analyzing', { productId });

    // Run AI analysis with timeout
    const analysisPromise = analyzeProduct(imageUrl);
    const timeoutPromise = new Promise<never>((_, reject) =>
      setTimeout(() => reject(new Error('Analysis timeout after 60s')), maxTimeout)
    );
    
    const analysisResult = await Promise.race([
      analysisPromise,
      timeoutPromise
    ]);

    const duration = Date.now() - startTime;
    console.log(`✅ AI analysis complete for product: ${productId} (${duration}ms)`);

    // Update product with all AI results atomically
    const updatedProduct = await db.updateProduct(productId, {
      vision_labels: analysisResult.labels,
      vision_provider: analysisResult.provider,
      title: analysisResult.title,
      description: analysisResult.description,
      category: analysisResult.category,
      brand: analysisResult.brand,
      condition: analysisResult.condition,
      our_price: analysisResult.estimatedPrice,
      status: 'ready',
      ai_raw_data: {
        labels: analysisResult.labels,
        colors: analysisResult.colors,
        text: analysisResult.text,
        provider: analysisResult.provider,
        analysis_started_at: new Date(startTime).toISOString(),
        analysis_completed_at: new Date().toISOString(),
        duration_ms: duration
      }
    });

    io.emit('product:ready', updatedProduct);
    console.log('📢 Product ready notification sent:', productId);

  } catch (error: any) {
    const duration = Date.now() - startTime;
    console.error(`❌ Analysis error for product ${productId} after ${duration}ms:`, error);
    
    // Update product with error state
    await db.updateProduct(productId, { 
      status: 'error',
      ai_raw_data: { 
        error: error.message,
        analysis_started_at: new Date(startTime).toISOString(),
        analysis_failed_at: new Date().toISOString(),
        duration_ms: duration
      } 
    });
    
    io.emit('product:error', { 
      productId, 
      error: 'Analysis failed - please try again',
      canRetry: true
    });
  }
}

// Socket.io connection handling
io.on('connection', (socket) => {
  console.log('🔌 WebSocket client connected:', socket.id);
  
  socket.on('disconnect', () => {
    console.log('🔌 WebSocket client disconnected:', socket.id);
  });

  socket.on('ping', () => {
    socket.emit('pong');
  });
});

// Global error handler (must be last)
app.use(errorHandler);

/**
 * Cleanup job: Reset stuck analyses
 * Runs every 5 minutes to catch analyses that failed without updating status
 */
setInterval(async () => {
  try {
    const fiveMinutesAgo = new Date(Date.now() - 5 * 60 * 1000);
    
    const result = await db.query(`
      UPDATE products 
      SET status = 'error',
          ai_raw_data = jsonb_set(
            COALESCE(ai_raw_data, '{}'::jsonb),
            '{error}',
            '"Analysis timed out - please retry"'
          )
      WHERE status = 'analyzing'
        AND updated_at < $1
      RETURNING id
    `, [fiveMinutesAgo]);
    
    if (result.rowCount && result.rowCount > 0) {
      console.log(`⚠️  Cleaned up ${result.rowCount} stuck analysis jobs`);
      
      // Emit error events for stuck products
      result.rows.forEach(row => {
        io.emit('product:error', {
          productId: row.id,
          error: 'Analysis timed out - please retry',
          canRetry: true
        });
      });
    }
  } catch (error) {
    console.error('Cleanup job error:', error);
  }
}, 5 * 60 * 1000); // Every 5 minutes

// Start server
const PORT = config.port;
server.listen(PORT, () => {
  console.log('');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('🚀 ListLift Backend API Server Started');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log(`📡 API Server: http://localhost:${PORT}`);
  console.log(`🔌 WebSocket: ws://localhost:${PORT}`);
  console.log(`🎨 Frontend: ${config.frontendUrl}`);
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  console.log('');
  
  // Log configuration status
  console.log('📋 Configuration Status:');
  console.log(`   Database: ${config.database.database}@${config.database.host}`);
  console.log(`   Storage: ${config.cloudinary.cloudName ? '✅ Cloudinary' : '⚠️ Not configured'}`);
  console.log(`   AI Vision: ${config.google.projectId ? '✅ Google Vision' : '⚠️ Fallback mode'}`);
  console.log(`   AI LLM: ${config.anthropic.apiKey ? '✅ Claude' : '⚠️ Fallback mode'}`);
  console.log('');
});

// Graceful shutdown
process.on('SIGTERM', async () => {
  console.log('SIGTERM received, closing server gracefully...');
  
  // Close HTTP server first (stop accepting new connections)
  server.close(async () => {
    console.log('✅ HTTP server closed');
    
    // Close database connections
    try {
      await db.close();
    } catch (error) {
      console.error('Error closing database:', error);
    }
    
    console.log('✅ Graceful shutdown complete');
    process.exit(0);
  });
  
  // Force shutdown after 10 seconds
  setTimeout(() => {
    console.error('⚠️  Forced shutdown after timeout');
    process.exit(1);
  }, 10000);
});

process.on('SIGINT', async () => {
  console.log('\nSIGINT received, closing server gracefully...');
  
  server.close(async () => {
    console.log('✅ HTTP server closed');
    
    try {
      await db.close();
    } catch (error) {
      console.error('Error closing database:', error);
    }
    
    console.log('✅ Graceful shutdown complete');
    process.exit(0);
  });
  
  setTimeout(() => {
    console.error('⚠️  Forced shutdown after timeout');
    process.exit(1);
  }, 10000);
});

// Handle uncaught errors
process.on('uncaughtException', (error) => {
  console.error('❌ Uncaught Exception:', error);
  process.exit(1);
});

process.on('unhandledRejection', (reason, promise) => {
  console.error('❌ Unhandled Rejection at:', promise, 'reason:', reason);
  process.exit(1);
});
