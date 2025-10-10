import vision from '@google-cloud/vision';
import Anthropic from '@anthropic-ai/sdk';
import { config } from '../config.js';
import { usageTracker } from '../usage-tracker.js';

export interface AILabel {
  label: string;
  confidence: number;
}

export interface AIAnalysisResult {
  labels: AILabel[];
  colors: string[];
  text: string[];
  title: string;
  description: string;
  category: string;
  brand?: string;
  condition?: string;
  estimatedPrice?: number;
  provider: string;
}

let visionClient: vision.ImageAnnotatorClient | null = null;
let anthropic: Anthropic | null = null;

// Initialize Google Cloud Vision with service account or API key
if (config.google.credentials) {
  try {
    visionClient = new vision.ImageAnnotatorClient({
      keyFilename: config.google.credentials,
      projectId: config.google.projectId
    });
    console.log('✅ Google Cloud Vision initialized (Service Account)');
  } catch (error) {
    console.warn('⚠️  Failed to initialize Google Cloud Vision with service account:', error);
  }
} else if (config.google.projectId) {
  try {
    // Try with default credentials or environment
    visionClient = new vision.ImageAnnotatorClient({
      projectId: config.google.projectId
    });
    console.log('✅ Google Cloud Vision initialized (Default Credentials)');
  } catch (error) {
    console.warn('⚠️  Failed to initialize Google Cloud Vision:', error);
  }
}

// Initialize Anthropic Claude
if (config.anthropic.apiKey) {
  anthropic = new Anthropic({
    apiKey: config.anthropic.apiKey
  });
  console.log('✅ Anthropic Claude initialized');
} else {
  console.warn('⚠️  ANTHROPIC_API_KEY not set, using fallback descriptions');
}

/**
 * Complete AI analysis of a product image
 * Combines vision detection and LLM-based description generation
 */
export async function analyzeProduct(imageUrl: string): Promise<AIAnalysisResult> {
  console.log('🎯 analyzeProduct() called for:', imageUrl);
  try {
    // Step 1: Vision Analysis
    console.log('📷 Step 1: Starting vision analysis...');
    const visionResult = await analyzeImageVision(imageUrl);
    console.log('📷 Vision result:', JSON.stringify(visionResult, null, 2));

    // Step 2: LLM Description Generation
    console.log('🤖 Step 2: Starting LLM description generation...');
    const llmResult = await generateProductDescription(imageUrl, visionResult);
    console.log('🤖 LLM result:', JSON.stringify(llmResult, null, 2));

    const finalResult = {
      ...visionResult,
      ...llmResult,
      provider: `${visionResult.provider}+${llmResult.provider}`
    };
    console.log('✅ analyzeProduct() complete:', JSON.stringify(finalResult, null, 2));
    return finalResult;
  } catch (error) {
    console.error('❌ AI Analysis error in analyzeProduct():', error);
    console.error('Stack trace:', (error as Error).stack);
    const fallback = generateFallbackResult(imageUrl);
    console.log('⚠️  Returning fallback result:', JSON.stringify(fallback, null, 2));
    return fallback;
  }
}

/**
 * Analyze image using Google Cloud Vision SDK or REST API fallback
 */
async function analyzeImageVision(imageUrl: string): Promise<{
  labels: AILabel[];
  colors: string[];
  text: string[];
  provider: string;
}> {
  // Try Google Cloud Vision SDK first (best for service accounts)
  if (visionClient) {
    // CHECK USAGE LIMIT BEFORE API CALL
    const usageCheck = usageTracker.canUseService('google_vision');
    if (!usageCheck.allowed) {
      console.error(usageCheck.reason);
      console.error('🛑 BLOCKING Google Vision API call to prevent charges!');
      throw new Error(usageCheck.reason);
    }

    try {
      console.log('🔍 Using Google Cloud Vision API (SDK)...');
      console.log(`📊 Current usage: ${usageCheck.usage?.current}/${usageCheck.usage?.limit} (${usageCheck.usage?.percentage.toFixed(1)}%)`);
      
      const [result] = await visionClient.annotateImage({
        image: { source: { imageUri: imageUrl } },
        features: [
          { type: 'LABEL_DETECTION', maxResults: 15 },
          { type: 'IMAGE_PROPERTIES' },
          { type: 'TEXT_DETECTION' },
          { type: 'OBJECT_LOCALIZATION', maxResults: 10 }
        ]
      });

      const labels: AILabel[] = (result.labelAnnotations || []).map(label => ({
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

      // Also get object detections
      const objects = (result.localizedObjectAnnotations || [])
        .map(obj => ({
          label: obj.name || '',
          confidence: obj.score || 0
        }));

      // Merge labels and objects, removing duplicates
      const allLabels = [...labels, ...objects]
        .filter((label, index, self) => 
          index === self.findIndex(l => l.label.toLowerCase() === label.label.toLowerCase())
        )
        .sort((a, b) => b.confidence - a.confidence);

      // RECORD SUCCESSFUL API CALL
      usageTracker.recordUsage('google_vision');

      console.log('✅ Google Cloud Vision analysis complete (SDK):', {
        labelsFound: allLabels.length,
        colorsFound: colors.length,
        textFound: text.length
      });

      return {
        labels: allLabels,
        colors,
        text,
        provider: 'google_vision_sdk'
      };
    } catch (error) {
      console.error('Google Cloud Vision SDK error:', error);
      // Fall through to REST API or other fallbacks
    }
  }

  // Try Google Cloud Vision REST API (if API key available)
  if (config.google.apiKey) {
    // CHECK USAGE LIMIT BEFORE API CALL
    const usageCheck = usageTracker.canUseService('google_vision');
    if (!usageCheck.allowed) {
      console.error(usageCheck.reason);
      console.error('🛑 BLOCKING Google Vision API call to prevent charges!');
      throw new Error(usageCheck.reason);
    }

    try {
      console.log('🔍 Using Google Cloud Vision API (REST)...');
      console.log(`📊 Current usage: ${usageCheck.usage?.current}/${usageCheck.usage?.limit} (${usageCheck.usage?.percentage.toFixed(1)}%)`);
      
      const response = await fetch(
        `https://vision.googleapis.com/v1/images:annotate?key=${config.google.apiKey}`,
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            requests: [
              {
                image: {
                  source: {
                    imageUri: imageUrl
                  }
                },
                features: [
                  { type: 'LABEL_DETECTION', maxResults: 15 },
                  { type: 'IMAGE_PROPERTIES', maxResults: 10 },
                  { type: 'TEXT_DETECTION', maxResults: 10 },
                  { type: 'OBJECT_LOCALIZATION', maxResults: 10 }
                ]
              }
            ]
          })
        }
      );

      if (!response.ok) {
        const errorText = await response.text();
        console.error('Google Vision REST API error:', response.status, errorText);
        throw new Error(`Vision API returned ${response.status}`);
      }

      const data = await response.json();
      const result = data.responses[0];

      if (result.error) {
        console.error('Google Vision API error:', result.error);
        throw new Error(result.error.message);
      }

      const labels: AILabel[] = (result.labelAnnotations || []).map((label: any) => ({
        label: label.description || '',
        confidence: label.score || 0
      }));

      const colors = (result.imagePropertiesAnnotation?.dominantColors?.colors || [])
        .slice(0, 5)
        .map((c: any) => rgbToHex(
          Math.round(c.color?.red || 0),
          Math.round(c.color?.green || 0),
          Math.round(c.color?.blue || 0)
        ));

      const text = (result.textAnnotations || [])
        .slice(1)
        .map((t: any) => t.description || '')
        .filter((t: string) => t.length > 0);

      const objects = (result.localizedObjectAnnotations || [])
        .map((obj: any) => ({
          label: obj.name || '',
          confidence: obj.score || 0
        }));

      const allLabels = [...labels, ...objects]
        .filter((label, index, self) => 
          index === self.findIndex(l => l.label.toLowerCase() === label.label.toLowerCase())
        )
        .sort((a, b) => b.confidence - a.confidence);

      // RECORD SUCCESSFUL API CALL
      usageTracker.recordUsage('google_vision');

      console.log('✅ Google Cloud Vision analysis complete (REST):', {
        labelsFound: allLabels.length,
        colorsFound: colors.length,
        textFound: text.length
      });

      return {
        labels: allLabels,
        colors,
        text,
        provider: 'google_vision_api'
      };
    } catch (error) {
      console.error('Google Cloud Vision REST API error:', error);
      // Fall through to Azure or fallback
    }
  }

  // Try Azure Computer Vision as secondary option
  if (config.azure.visionKey && config.azure.visionEndpoint) {
    // CHECK USAGE LIMIT BEFORE API CALL
    const usageCheck = usageTracker.canUseService('azure_vision');
    if (!usageCheck.allowed) {
      console.error(usageCheck.reason);
      console.error('🛑 BLOCKING Azure Vision API call to prevent charges!');
      throw new Error(usageCheck.reason);
    }

    try {
      console.log('🔍 Trying Azure Computer Vision...');
      console.log(`📊 Current usage: ${usageCheck.usage?.current}/${usageCheck.usage?.limit} (${usageCheck.usage?.percentage.toFixed(1)}%)`);
      
      const response = await fetch(
        `${config.azure.visionEndpoint}/vision/v3.2/analyze?visualFeatures=Categories,Tags,Description,Color,Objects&language=en`,
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Ocp-Apim-Subscription-Key': config.azure.visionKey
          },
          body: JSON.stringify({
            url: imageUrl
          })
        }
      );

      if (!response.ok) {
        throw new Error(`Azure Vision returned ${response.status}`);
      }

      const data = await response.json();

      const labels: AILabel[] = [
        ...(data.tags || []).map((tag: any) => ({
          label: tag.name,
          confidence: tag.confidence
        })),
        ...(data.objects || []).map((obj: any) => ({
          label: obj.object,
          confidence: obj.confidence
        }))
      ]
        .filter((label, index, self) => 
          index === self.findIndex(l => l.label.toLowerCase() === label.label.toLowerCase())
        )
        .sort((a, b) => b.confidence - a.confidence)
        .slice(0, 15);

      const colors = [
        data.color?.dominantColorForeground,
        data.color?.dominantColorBackground,
        data.color?.accentColor
      ]
        .filter(Boolean)
        .map((c: string) => c.startsWith('#') ? c : `#${c}`);

      // RECORD SUCCESSFUL API CALL
      usageTracker.recordUsage('azure_vision');

      console.log('✅ Azure Computer Vision analysis complete');

      return {
        labels,
        colors,
        text: [],
        provider: 'azure_vision'
      };
    } catch (error) {
      console.error('Azure Computer Vision error:', error);
      // Fall through to fallback
    }
  }

  // Fallback vision analysis
  console.log('⚠️  Using fallback vision detection');
  const filename = imageUrl.split('/').pop()?.toLowerCase() || '';
  const labels: AILabel[] = [
    { label: 'Product', confidence: 0.9 },
    { label: 'Item', confidence: 0.85 }
  ];

  // Add category hints based on filename
  if (filename.includes('book')) labels.push({ label: 'Book', confidence: 0.8 });
  else if (filename.includes('cloth') || filename.includes('shirt')) labels.push({ label: 'Clothing', confidence: 0.8 });
  else if (filename.includes('electronic')) labels.push({ label: 'Electronics', confidence: 0.8 });

  return {
    labels,
    colors: ['#808080'],
    text: [],
    provider: 'fallback'
  };
}

/**
 * Generate product description using Claude AI
 */
async function generateProductDescription(
  imageUrl: string,
  visionResult: { labels: AILabel[]; colors: string[]; text: string[] }
): Promise<{
  title: string;
  description: string;
  category: string;
  brand?: string;
  condition?: string;
  estimatedPrice?: number;
  provider: string;
}> {
  if (anthropic) {
    // CHECK USAGE LIMIT BEFORE API CALL
    const usageCheck = usageTracker.canUseService('anthropic');
    if (!usageCheck.allowed) {
      console.error(usageCheck.reason);
      console.error('🛑 BLOCKING Anthropic API call to prevent charges!');
      throw new Error(usageCheck.reason);
    }

    try {
      console.log('🤖 Using Claude AI for description generation...');
      console.log(`📊 Current usage: ${usageCheck.usage?.current}/${usageCheck.usage?.limit}`);
      
      // Download and convert image to base64
      const response = await fetch(imageUrl);
      const arrayBuffer = await response.arrayBuffer();
      const base64Image = Buffer.from(arrayBuffer).toString('base64');
      
      const contentType = response.headers.get('content-type') || 'image/jpeg';
      const mediaType = contentType as 'image/jpeg' | 'image/png' | 'image/gif' | 'image/webp';

      // Build comprehensive context from vision analysis
      const topLabels = visionResult.labels
        .slice(0, 8)
        .map(l => `${l.label} (${Math.round(l.confidence * 100)}%)`)
        .join(', ');

      const colorsInfo = visionResult.colors.length > 0 
        ? `\nColors present: ${visionResult.colors.join(', ')}` 
        : '';

      const ocrText = visionResult.text.length > 0
        ? `\nVisible text/branding: "${visionResult.text.slice(0, 8).join(', ')}"`
        : '';

      // Identify likely product type from labels
      const productType = visionResult.labels[0]?.label || 'item';

      const prompt = `You are an expert marketplace listing writer creating product descriptions for resale platforms like eBay, Poshmark, or Facebook Marketplace.

=== VISION AI DETECTED ===
Key objects: ${topLabels}${colorsInfo}${ocrText}

=== YOUR TASK ===
Create a compelling, honest marketplace listing that will attract buyers and close sales.

Return ONLY valid JSON (no markdown):
{
  "title": "Eye-catching title with key details (50-80 chars)",
  "description": "Persuasive 2-3 paragraph description (150-250 words) that:
    - Opens with what makes this ${productType} special
    - Describes condition honestly with positive framing
    - Lists key features and benefits
    - Mentions any flaws or wear (builds trust)
    - Ends with a call-to-action",
  "category": "electronics|clothing|home|toys|books|sports|collectibles|other",
  "brand": "Brand name if visible, otherwise null",
  "condition": "new|like_new|good|fair|poor",
  "estimatedPrice": Number or null (realistic resale price in USD)
}

=== GUIDELINES ===
✓ Use specific, searchable keywords in title
✓ Write description in first person ("I'm selling...")
✓ Be enthusiastic but authentic - buyers spot fake hype
✓ Mention material, size, color, or other key specs
✓ If OCR text shows a brand, include it prominently
✓ Price competitively for quick sale (check similar sold items)
✓ Honesty about flaws = more sales and fewer returns

=== EXAMPLES OF GOOD TITLES ===
- "Nike Air Max 90 Women's Sneakers White/Pink Size 8 - Excellent Condition"
- "Vintage Pyrex Mixing Bowl Set - Turquoise Pattern - Complete 4pc"
- "PlayStation 5 Console Digital Edition - Like New - Original Box"

Create the listing now!`;

      const message = await anthropic.messages.create({
        model: 'claude-3-5-sonnet-20241022',
        max_tokens: 1500,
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

      // Extract JSON from response
      let jsonStr = responseText.trim();
      if (jsonStr.startsWith('```json')) {
        jsonStr = jsonStr.replace(/```json\n?/g, '').replace(/```\n?$/g, '');
      } else if (jsonStr.startsWith('```')) {
        jsonStr = jsonStr.replace(/```\n?/g, '');
      }

      const parsed = JSON.parse(jsonStr);

      // RECORD SUCCESSFUL API CALL
      usageTracker.recordUsage('anthropic');

      console.log('✅ Claude AI description generated');

      return {
        title: parsed.title || 'Untitled Product',
        description: parsed.description || 'No description available',
        category: parsed.category || 'other',
        brand: parsed.brand || undefined,
        condition: parsed.condition || undefined,
        estimatedPrice: parsed.estimatedPrice || undefined,
        provider: 'claude'
      };
    } catch (error) {
      console.error('Claude API error:', error);
      // Fall through to fallback
    }
  }

  // Fallback LLM generation - use OCR text and labels intelligently
  console.log('⚠️  Using fallback description generation');
  const topLabel = visionResult.labels[0]?.label || 'Product';
  const category = inferCategory(visionResult.labels);
  
  // Try to improve title using OCR text for brand/product name
  let title = `${topLabel} - Quality Pre-owned Item`;
  if (visionResult.text.length > 0) {
    // Look for potential brand names or product identifiers in OCR text
    const textStr = visionResult.text.slice(0, 3).join(' ');
    // Use OCR text if it's a reasonable length and not too generic
    if (textStr.length > 3 && textStr.length < 50 && !textStr.match(/^[0-9]+$/)) {
      title = `${textStr} - ${topLabel}`;
    }
  }
  
  // Build a more compelling description using available data
  const labelsList = visionResult.labels
    .slice(0, 5)
    .map(l => l.label.toLowerCase())
    .join(', ');
  
  const colorInfo = visionResult.colors.length > 0
    ? ` Available in ${visionResult.colors.length > 1 ? 'colors including' : ''} ${visionResult.colors[0]}.`
    : '';
  
  const textInfo = visionResult.text.length > 0
    ? ` Product features visible text/branding: "${visionResult.text.slice(0, 3).join(', ')}".`
    : '';
  
  // Create more engaging marketplace-style description
  const openings: Record<string, string> = {
    'electronics': 'Looking for great tech at a great price?',
    'clothing': 'Stylish find, amazing value!',
    'books': 'Perfect addition to your reading list!',
    'toys': 'Fun for less!',
    'home': 'Upgrade your space today!',
    'sports': 'Get active for less!',
    'collectibles': 'Rare find alert!'
  };
  
  const opening = openings[category] || 'Great deal alert!';
  const featureInfo = labelsList ? ` Features: ${labelsList}.` : '';
  
  const description = `${opening} I'm selling this quality ${topLabel.toLowerCase()} in good pre-owned condition.${featureInfo}${colorInfo}${textInfo}

Condition: Well-maintained with normal signs of gentle use, but plenty of life left! Ready for its next owner.

✓ Ships fast
✓ Priced to sell
✓ Great value

Message me with any questions!`;
  
  return {
    title,
    description,
    category,
    condition: 'good',
    provider: 'fallback'
  };
}

/**
 * Generate fallback result when AI services are unavailable
 */
function generateFallbackResult(imageUrl: string): AIAnalysisResult {
  const filename = imageUrl.split('/').pop()?.toLowerCase() || '';
  
  return {
    labels: [
      { label: 'Product', confidence: 0.9 },
      { label: 'Item', confidence: 0.85 }
    ],
    colors: ['#808080'],
    text: [],
    title: 'Product for Sale',
    description: 'Quality item available for purchase. Please review the images carefully for details about condition and features.',
    category: 'other',
    provider: 'fallback'
  };
}

/**
 * Infer category from vision labels with improved matching
 */
function inferCategory(labels: AILabel[]): string {
  const categoryMap: Record<string, { keywords: string[], priority: number }> = {
    'electronics': { 
      keywords: ['electronics', 'computer', 'phone', 'laptop', 'tablet', 'camera', 'monitor', 'keyboard', 'mouse', 'headphones', 'speaker', 'console', 'device', 'gadget', 'charger', 'cable'],
      priority: 10 
    },
    'clothing': { 
      keywords: ['clothing', 'apparel', 'shirt', 'dress', 'pants', 'jeans', 'jacket', 'coat', 'sweater', 'shoes', 'sneakers', 'boots', 'sandals', 'hat', 'scarf', 'gloves', 'socks', 'underwear', 'swimwear', 'activewear'],
      priority: 9 
    },
    'books': { 
      keywords: ['book', 'novel', 'textbook', 'magazine', 'publication', 'reading', 'literature'],
      priority: 10 
    },
    'toys': { 
      keywords: ['toy', 'game', 'doll', 'puzzle', 'lego', 'board game', 'action figure', 'plush', 'stuffed'],
      priority: 8 
    },
    'home': { 
      keywords: ['furniture', 'kitchenware', 'appliance', 'decor', 'lamp', 'chair', 'table', 'desk', 'shelf', 'cabinet', 'mirror', 'rug', 'curtain', 'bedding', 'pillow', 'utensil', 'dish', 'pot', 'pan', 'vase'],
      priority: 7 
    },
    'sports': { 
      keywords: ['sports', 'fitness', 'athletic', 'bicycle', 'bike', 'exercise', 'gym', 'workout', 'basketball', 'football', 'soccer', 'tennis', 'golf', 'yoga', 'running'],
      priority: 8 
    },
    'collectibles': { 
      keywords: ['collectible', 'art', 'vintage', 'antique', 'rare', 'limited edition', 'memorabilia', 'figurine'],
      priority: 6 
    }
  };

  // Score each category based on label matches
  const categoryScores: Record<string, number> = {};

  for (const label of labels) {
    const lowerLabel = label.label.toLowerCase();
    const confidence = label.confidence;

    for (const [category, config] of Object.entries(categoryMap)) {
      for (const keyword of config.keywords) {
        if (lowerLabel.includes(keyword)) {
          // Score = confidence * priority * match quality
          const matchQuality = keyword.length / lowerLabel.length; // Prefer exact matches
          const score = confidence * config.priority * matchQuality;
          categoryScores[category] = (categoryScores[category] || 0) + score;
        }
      }
    }
  }

  // Return category with highest score
  const categories = Object.entries(categoryScores).sort((a, b) => b[1] - a[1]);
  return categories.length > 0 ? categories[0][0] : 'other';
}

/**
 * Convert RGB to hex color code
 */
function rgbToHex(r: number, g: number, b: number): string {
  return '#' + [r, g, b]
    .map(x => Math.max(0, Math.min(255, x)).toString(16).padStart(2, '0'))
    .join('');
}
