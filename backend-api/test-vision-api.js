#!/usr/bin/env node

/**
 * Test Google Cloud Vision API integration using Service Account
 * Run: node test-vision-api.js
 */

import vision from '@google-cloud/vision';
import dotenv from 'dotenv';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Load .env from project root
dotenv.config({ path: path.join(__dirname, '../.env') });

const GOOGLE_APPLICATION_CREDENTIALS = process.env.GOOGLE_APPLICATION_CREDENTIALS;
const GOOGLE_CLOUD_PROJECT_ID = process.env.GOOGLE_CLOUD_PROJECT_ID;

// Test image URL (Cloudinary demo image)
const TEST_IMAGE_URL = 'https://res.cloudinary.com/demo/image/upload/sample.jpg';

async function testGoogleVisionAPI() {
  console.log('🧪 Testing Google Cloud Vision API Integration\n');
  console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');

  if (!GOOGLE_APPLICATION_CREDENTIALS) {
    console.error('❌ GOOGLE_APPLICATION_CREDENTIALS not found in .env file');
    console.error('   Expected: GOOGLE_APPLICATION_CREDENTIALS=./gen-lang-client-0033145844-6380c7507701.json');
    process.exit(1);
  }

  if (!GOOGLE_CLOUD_PROJECT_ID) {
    console.error('❌ GOOGLE_CLOUD_PROJECT_ID not found in .env file');
    console.error('   Expected: GOOGLE_CLOUD_PROJECT_ID=gen-lang-client-0033145844');
    process.exit(1);
  }

  const credentialsPath = path.join(__dirname, '..', GOOGLE_APPLICATION_CREDENTIALS);
  console.log('✅ Service Account found:', GOOGLE_APPLICATION_CREDENTIALS);
  console.log('✅ Project ID:', GOOGLE_CLOUD_PROJECT_ID);
  console.log('✅ Full path:', credentialsPath, '\n');

  console.log('📸 Testing with image:', TEST_IMAGE_URL, '\n');

  try {
    // Initialize Vision client with service account
    const client = new vision.ImageAnnotatorClient({
      keyFilename: credentialsPath,
      projectId: GOOGLE_CLOUD_PROJECT_ID
    });

    console.log('🔍 Calling Google Cloud Vision API...\n');

    // Annotate the image
    const [result] = await client.annotateImage({
      image: { source: { imageUri: TEST_IMAGE_URL } },
      features: [
        { type: 'LABEL_DETECTION', maxResults: 10 },
        { type: 'IMAGE_PROPERTIES' },
        { type: 'TEXT_DETECTION' },
        { type: 'OBJECT_LOCALIZATION', maxResults: 5 }
      ]
    });

    if (result.error) {
      console.error('❌ Vision API Error:', result.error);
      process.exit(1);
    }

    console.log('✅ Google Cloud Vision API is working!\n');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');

    // Display Label Detection Results
    if (result.labelAnnotations && result.labelAnnotations.length > 0) {
      console.log('🏷️  LABEL DETECTION RESULTS:');
      result.labelAnnotations.forEach((label, index) => {
        const confidence = Math.round((label.score || 0) * 100);
        console.log(`   ${index + 1}. ${label.description} (${confidence}% confidence)`);
      });
      console.log('');
    }

    // Display Object Detection Results
    if (result.localizedObjectAnnotations && result.localizedObjectAnnotations.length > 0) {
      console.log('📦 OBJECT DETECTION RESULTS:');
      result.localizedObjectAnnotations.forEach((obj, index) => {
        const confidence = Math.round((obj.score || 0) * 100);
        console.log(`   ${index + 1}. ${obj.name} (${confidence}% confidence)`);
      });
      console.log('');
    }

    // Display Dominant Colors
    if (result.imagePropertiesAnnotation?.dominantColors?.colors) {
      console.log('🎨 DOMINANT COLORS:');
      result.imagePropertiesAnnotation.dominantColors.colors.slice(0, 5).forEach((color, index) => {
        const r = Math.round(color.color?.red || 0);
        const g = Math.round(color.color?.green || 0);
        const b = Math.round(color.color?.blue || 0);
        const hex = '#' + [r, g, b].map(x => x.toString(16).padStart(2, '0')).join('');
        const percent = Math.round((color.pixelFraction || 0) * 100);
        console.log(`   ${index + 1}. ${hex} (RGB: ${r}, ${g}, ${b}) - ${percent}% of image`);
      });
      console.log('');
    }

    // Display Text Detection
    if (result.textAnnotations && result.textAnnotations.length > 0) {
      console.log('📝 TEXT DETECTION:');
      if (result.textAnnotations[0]) {
        console.log(`   Full text: "${result.textAnnotations[0].description}"`);
      }
      console.log('');
    }

    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log('✅ All tests passed! Google Cloud Vision is ready to use.');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');

  } catch (error) {
    console.error('❌ Test failed:', error.message);
    console.error('\nError details:', error);
    process.exit(1);
  }
}

// Run the test
testGoogleVisionAPI();
