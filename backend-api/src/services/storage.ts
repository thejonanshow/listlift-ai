import { v2 as cloudinary } from 'cloudinary';
import sharp from 'sharp';
import { config } from '../config.js';
import { usageTracker } from '../usage-tracker.js';

// Configure Cloudinary
cloudinary.config({
  cloud_name: config.cloudinary.cloudName,
  api_key: config.cloudinary.apiKey,
  api_secret: config.cloudinary.apiSecret
});

export interface UploadResult {
  secure_url: string;
  thumbnail_url: string;
  public_id: string;
  format: string;
  width: number;
  height: number;
  bytes: number;
}

export async function uploadToCloudinary(buffer: Buffer): Promise<UploadResult> {
  // CHECK USAGE LIMIT BEFORE UPLOAD
  const usageCheck = usageTracker.canUseService('cloudinary');
  if (!usageCheck.allowed) {
    console.error(usageCheck.reason);
    console.error('🛑 BLOCKING Cloudinary upload to prevent charges!');
    throw new Error(usageCheck.reason);
  }

  console.log(`📊 Cloudinary usage: ${usageCheck.usage?.current}/${usageCheck.usage?.limit} (${usageCheck.usage?.percentage.toFixed(1)}%)`);

  try {
    // Optimize image with Sharp before uploading
    const optimizedBuffer = await sharp(buffer)
      .resize(2000, 2000, {
        fit: 'inside',
        withoutEnlargement: true
      })
      .jpeg({ quality: 85, progressive: true })
      .toBuffer();

    // Create thumbnail
    const thumbnailBuffer = await sharp(buffer)
      .resize(400, 400, {
        fit: 'cover'
      })
      .jpeg({ quality: 80 })
      .toBuffer();

    // Upload main image
    const mainResult = await new Promise<any>((resolve, reject) => {
      const uploadStream = cloudinary.uploader.upload_stream(
        {
          folder: 'listlift',
          resource_type: 'image',
          transformation: [
            { quality: 'auto:good' },
            { fetch_format: 'auto' }
          ]
        },
        (error, result) => {
          if (error) reject(error);
          else resolve(result);
        }
      );
      uploadStream.end(optimizedBuffer);
    });

    // Upload thumbnail
    const thumbnailResult = await new Promise<any>((resolve, reject) => {
      const uploadStream = cloudinary.uploader.upload_stream(
        {
          folder: 'listlift/thumbnails',
          resource_type: 'image',
          transformation: [
            { width: 400, height: 400, crop: 'fill' },
            { quality: 'auto:good' }
          ]
        },
        (error, result) => {
          if (error) reject(error);
          else resolve(result);
        }
      );
      uploadStream.end(thumbnailBuffer);
    });

    // RECORD SUCCESSFUL UPLOADS (2 uploads: main + thumbnail)
    usageTracker.recordUsage('cloudinary');
    usageTracker.recordUsage('cloudinary');

    return {
      secure_url: mainResult.secure_url,
      thumbnail_url: thumbnailResult.secure_url,
      public_id: mainResult.public_id,
      format: mainResult.format,
      width: mainResult.width,
      height: mainResult.height,
      bytes: mainResult.bytes
    };
  } catch (error) {
    console.error('Cloudinary upload error:', error);
    throw new Error(`Failed to upload image: ${error instanceof Error ? error.message : 'Unknown error'}`);
  }
}

export async function deleteFromCloudinary(publicId: string): Promise<void> {
  try {
    await cloudinary.uploader.destroy(publicId);
  } catch (error) {
    console.error('Cloudinary delete error:', error);
    throw new Error(`Failed to delete image: ${error instanceof Error ? error.message : 'Unknown error'}`);
  }
}
