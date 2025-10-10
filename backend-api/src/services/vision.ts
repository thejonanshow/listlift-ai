import vision from '@google-cloud/vision';
import { config } from '../config.js';

export interface VisionLabel {
  label: string;
  confidence: number;
}

export interface VisionResult {
  labels: VisionLabel[];
  colors: string[];
  text: string[];
  provider: string;
}

let visionClient: vision.ImageAnnotatorClient | null = null;

// Initialize Google Cloud Vision if credentials are available
if (config.google.credentials && config.google.projectId) {
  try {
    visionClient = new vision.ImageAnnotatorClient({
      keyFilename: config.google.credentials,
      projectId: config.google.projectId
    });
    console.log('✅ Google Cloud Vision initialized');
  } catch (error) {
    console.warn('⚠️  Failed to initialize Google Cloud Vision:', error);
  }
}

export async function analyzeImage(imageUrl: string): Promise<VisionResult> {
  if (visionClient) {
    return analyzeWithGoogleVision(imageUrl);
  } else {
    return analyzeWithFallback(imageUrl);
  }
}

async function analyzeWithGoogleVision(imageUrl: string): Promise<VisionResult> {
  try {
    const [result] = await visionClient!.annotateImage({
      image: { source: { imageUri: imageUrl } },
      features: [
        { type: 'LABEL_DETECTION', maxResults: 10 },
        { type: 'IMAGE_PROPERTIES' },
        { type: 'TEXT_DETECTION' }
      ]
    });

    const labels: VisionLabel[] = (result.labelAnnotations || []).map(label => ({
      label: label.description || '',
      confidence: label.score || 0
    }));

    const colors = (result.imagePropertiesAnnotation?.dominantColors?.colors || [])
      .slice(0, 5)
      .map(c => rgbToHex(
        Math.round((c.color?.red || 0)),
        Math.round((c.color?.green || 0)),
        Math.round((c.color?.blue || 0))
      ));

    const text = result.textAnnotations?.slice(1).map(t => t.description || '') || [];

    return {
      labels,
      colors,
      text,
      provider: 'google_vision'
    };
  } catch (error) {
    console.error('Google Vision API error:', error);
    return analyzeWithFallback(imageUrl);
  }
}

// Fallback analysis when Google Vision is not available
async function analyzeWithFallback(imageUrl: string): Promise<VisionResult> {
  // Extract filename hints for basic categorization
  const filename = imageUrl.split('/').pop()?.toLowerCase() || '';
  
  const labels: VisionLabel[] = [
    { label: 'Product', confidence: 0.9 },
    { label: 'Item', confidence: 0.85 }
  ];

  // Add category hints based on common patterns
  if (filename.includes('book')) {
    labels.push({ label: 'Book', confidence: 0.8 });
  } else if (filename.includes('cloth') || filename.includes('shirt')) {
    labels.push({ label: 'Clothing', confidence: 0.8 });
  } else if (filename.includes('electronic')) {
    labels.push({ label: 'Electronics', confidence: 0.8 });
  }

  return {
    labels,
    colors: ['#808080'], // Default gray
    text: [],
    provider: 'fallback'
  };
}

function rgbToHex(r: number, g: number, b: number): string {
  return '#' + [r, g, b]
    .map(x => x.toString(16).padStart(2, '0'))
    .join('');
}
