import dotenv from 'dotenv';
import path from 'path';

// Load .env from project root (one level up from backend-api)
dotenv.config({ path: path.join(process.cwd(), '../.env') });

export const config = {
  port: parseInt(process.env.PORT || '3001', 10),
  frontendUrl: process.env.FRONTEND_URL || 'http://localhost:3000',
  
  database: {
    connectionString: process.env.DATABASE_URL || '',
    // Fallback to individual params if no connection string
    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT || '5432', 10),
    database: process.env.DB_NAME || 'listlift',
    user: process.env.DB_USER || 'postgres',
    password: process.env.DB_PASSWORD || 'postgres'
  },
  
  cloudinary: {
    cloudName: process.env.CLOUDINARY_CLOUD_NAME || '',
    apiKey: process.env.CLOUDINARY_API_KEY || '',
    apiSecret: process.env.CLOUDINARY_API_SECRET || ''
  },
  
  google: {
    projectId: process.env.GOOGLE_CLOUD_PROJECT_ID || '',
    apiKey: process.env.GOOGLE_CLOUD_API_KEY || '',
    credentials: process.env.GOOGLE_APPLICATION_CREDENTIALS 
      ? path.join(process.cwd(), '..', process.env.GOOGLE_APPLICATION_CREDENTIALS)
      : ''
  },
  
  anthropic: {
    apiKey: process.env.ANTHROPIC_API_KEY || ''
  },

  azure: {
    visionKey: process.env.AZURE_VISION_KEY || '',
    visionEndpoint: process.env.AZURE_VISION_ENDPOINT || ''
  }
};

// Validate required config
const requiredVars = [
  'CLOUDINARY_CLOUD_NAME',
  'CLOUDINARY_API_KEY',
  'CLOUDINARY_API_SECRET'
];

const missing = requiredVars.filter(v => !process.env[v]);
if (missing.length > 0) {
  console.warn('⚠️  Missing environment variables:', missing.join(', '));
  console.warn('⚠️  Some features may not work properly');
} else {
  console.log('✅ Cloudinary configured:', config.cloudinary.cloudName);
}

// Log AI service availability
if (config.anthropic.apiKey) {
  console.log('✅ Claude AI configured');
} else {
  console.warn('⚠️  Claude AI not configured (will use fallback descriptions)');
}

if (config.google.credentials || config.google.apiKey) {
  console.log('✅ Google Cloud Vision configured');
} else {
  console.warn('⚠️  Google Cloud Vision not configured (will use fallback detection)');
}

if (config.azure.visionKey && config.azure.visionEndpoint) {
  console.log('✅ Azure Computer Vision configured');
}
