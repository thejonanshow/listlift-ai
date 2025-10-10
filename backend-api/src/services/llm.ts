import Anthropic from '@anthropic-ai/sdk';
import { config } from '../config.js';
import { VisionResult } from './vision.js';

export interface LLMResult {
  title: string;
  description: string;
  category: string;
  brand?: string;
  condition?: string;
  estimatedPrice?: number;
  provider: string;
}

let anthropic: Anthropic | null = null;

if (config.anthropic.apiKey) {
  anthropic = new Anthropic({
    apiKey: config.anthropic.apiKey
  });
  console.log('✅ Anthropic Claude initialized');
} else {
  console.warn('⚠️  ANTHROPIC_API_KEY not set, using fallback descriptions');
}

export async function generateDescription(
  imageUrl: string,
  visionResult: VisionResult
): Promise<LLMResult> {
  if (anthropic) {
    return generateWithClaude(imageUrl, visionResult);
  } else {
    return generateFallback(visionResult);
  }
}

async function generateWithClaude(
  imageUrl: string,
  visionResult: VisionResult
): Promise<LLMResult> {
  try {
    // Download image and convert to base64
    const response = await fetch(imageUrl);
    const arrayBuffer = await response.arrayBuffer();
    const base64Image = Buffer.from(arrayBuffer).toString('base64');
    
    // Determine media type
    const contentType = response.headers.get('content-type') || 'image/jpeg';
    const mediaType = contentType as 'image/jpeg' | 'image/png' | 'image/gif' | 'image/webp';

    const labelsText = visionResult.labels
      .map(l => `${l.label} (${Math.round(l.confidence * 100)}%)`)
      .join(', ');

    const colorsText = visionResult.colors.length > 0 
      ? `Colors detected: ${visionResult.colors.join(', ')}.` 
      : '';

    const textContent = visionResult.text.length > 0
      ? `Text in image: "${visionResult.text.slice(0, 5).join(' ')}"${visionResult.text.length > 5 ? '...' : ''}`
      : '';

    const prompt = `You are analyzing a product image for an online resale marketplace (like eBay or Facebook Marketplace).

Vision AI Analysis:
- Labels: ${labelsText}
${colorsText ? '- ' + colorsText : ''}
${textContent ? '- ' + textContent : ''}

Please provide a complete product analysis in JSON format:
{
  "title": "Catchy, SEO-friendly title (50-80 characters)",
  "description": "Detailed, compelling description highlighting key features, condition, and value (150-250 words)",
  "category": "Most appropriate category: electronics, clothing, home, toys, books, sports, collectibles, or other",
  "brand": "Brand name if identifiable, otherwise null",
  "condition": "One of: new, like_new, good, fair, poor",
  "estimatedPrice": "Estimated resale price in USD (number only) based on condition and item type, or null if uncertain"
}

Guidelines:
- Write the description as if selling on eBay/Facebook Marketplace
- Highlight condition, features, and what makes this item valuable
- Be honest about any wear or defects you can see
- Price should be realistic for resale market
- Use enthusiastic but honest language
- If text is visible (labels, brands, model numbers), incorporate it into the description`;

    const message = await anthropic!.messages.create({
      model: 'claude-3-5-sonnet-20241022',
      max_tokens: 1024,
      messages: [
        {
          role: 'user',
          content: [
            {
              type: 'image',
              source: {
                type: 'base64',
                media_type: mediaType,
                data: base64Image
              }
            },
            {
              type: 'text',
              text: prompt
            }
          ]
        }
      ]
    });

    const responseText = message.content[0].type === 'text' 
      ? message.content[0].text 
      : '';

    // Extract JSON from response (handle markdown code blocks)
    let jsonStr = responseText.trim();
    if (jsonStr.startsWith('```json')) {
      jsonStr = jsonStr.replace(/```json\n?/g, '').replace(/```\n?$/g, '');
    } else if (jsonStr.startsWith('```')) {
      jsonStr = jsonStr.replace(/```\n?/g, '');
    }

    const parsed = JSON.parse(jsonStr);

    return {
      title: parsed.title || 'Untitled Product',
      description: parsed.description || 'No description available',
      category: parsed.category || 'other',
      brand: parsed.brand || undefined,
      condition: parsed.condition || 'good',
      estimatedPrice: parsed.estimatedPrice || undefined,
      provider: 'claude'
    };
  } catch (error) {
    console.error('Claude API error:', error);
    return generateFallback(visionResult);
  }
}

function generateFallback(visionResult: VisionResult): LLMResult {
  console.log('⚠️  Using fallback description generation');
  const topLabel = visionResult.labels[0]?.label || 'Product';
  const category = inferCategory(visionResult.labels);
  
  // Try to improve title using OCR text
  let title = `${topLabel} - Quality Pre-owned Item`;
  if (visionResult.text.length > 0) {
    // If we have text, try to use it for a better title
    const textStr = visionResult.text.slice(0, 3).join(' ');
    if (textStr.length > 3 && textStr.length < 50) {
      title = `${textStr} - ${topLabel}`;
    }
  }
  
  // Build a more detailed description
  const features = visionResult.labels.slice(0, 3).map(l => l.label).join(', ');
  const colorInfo = visionResult.colors.length > 0 
    ? ` Available in ${visionResult.colors.slice(0, 2).join(' and ')}.`
    : '';
  
  const description = `Quality pre-owned ${topLabel.toLowerCase()} in good condition. ${
    features ? `Features include: ${features}.` : ''
  }${colorInfo} ${
    visionResult.text.length > 0 
      ? `Text/Labels: "${visionResult.text.slice(0, 3).join(' ')}". ` 
      : ''
  }Perfect for everyday use. Ready for a new home!`;
  
  return {
    title,
    description,
    category,
    brand: undefined,
    condition: 'good',
    estimatedPrice: undefined,
    provider: 'fallback'
  };
}

function inferCategory(labels: { label: string; confidence: number }[]): string {
  const categoryMap: { [key: string]: string } = {
    'book': 'books',
    'clothing': 'clothing',
    'apparel': 'clothing',
    'shirt': 'clothing',
    'pants': 'clothing',
    'shoe': 'clothing',
    'electronics': 'electronics',
    'computer': 'electronics',
    'phone': 'electronics',
    'camera': 'electronics',
    'toy': 'toys',
    'game': 'toys',
    'furniture': 'home',
    'kitchenware': 'home',
    'appliance': 'home',
    'decor': 'home',
    'sports': 'sports',
    'fitness': 'sports',
    'collectible': 'collectibles',
    'antique': 'collectibles',
    'vintage': 'collectibles'
  };

  for (const label of labels) {
    const lowerLabel = label.label.toLowerCase();
    for (const [keyword, category] of Object.entries(categoryMap)) {
      if (lowerLabel.includes(keyword)) {
        return category;
      }
    }
  }

  return 'other';
}
