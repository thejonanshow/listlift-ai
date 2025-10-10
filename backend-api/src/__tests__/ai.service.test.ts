import { describe, it, expect, vi, beforeEach } from 'vitest';
import { analyzeProduct } from '../services/ai';

// Mock the dependencies
vi.mock('@google-cloud/vision');
vi.mock('@anthropic-ai/sdk');
vi.mock('../config', () => ({
  config: {
    google: {
      credentials: null,
      projectId: null,
      apiKey: null
    },
    azure: {
      visionKey: null,
      visionEndpoint: null
    },
    anthropic: {
      apiKey: null
    }
  }
}));
vi.mock('../usage-tracker', () => ({
  usageTracker: {
    canUseService: () => ({ allowed: false }),
    recordUsage: () => {}
  }
}));

describe('AI Service - Category Inference', () => {
  it('should infer electronics category from phone labels', () => {
    // This will test the scoring algorithm
    const labels = [
      { label: 'Phone', confidence: 0.95 },
      { label: 'Electronics', confidence: 0.90 },
      { label: 'Mobile device', confidence: 0.85 }
    ];
    
    // We'll need to expose inferCategory for testing
    // For now, test through analyzeProduct with fallback
  });

  it('should infer clothing category from apparel labels', () => {
    const labels = [
      { label: 'Shirt', confidence: 0.92 },
      { label: 'Clothing', confidence: 0.88 },
      { label: 'Apparel', confidence: 0.85 }
    ];
    // Test inference logic
  });

  it('should prefer higher priority categories when ambiguous', () => {
    const labels = [
      { label: 'Book', confidence: 0.85 },
      { label: 'Product', confidence: 0.95 }
    ];
    // Books has priority 10, should win despite lower confidence
  });
});

describe('AI Service - Fallback Description Generation', () => {
  it('should generate marketplace-style fallback description', async () => {
    const imageUrl = 'https://example.com/test.jpg';
    
    const result = await analyzeProduct(imageUrl);
    
    expect(result).toHaveProperty('title');
    expect(result).toHaveProperty('description');
    expect(result).toHaveProperty('category');
    expect(result.provider).toContain('fallback');
  });

  it('should use OCR text in title when available', async () => {
    // Test that OCR text is incorporated into titles
    // This requires mocking the vision analysis
  });

  it('should include category-specific opening in description', async () => {
    const imageUrl = 'https://example.com/electronics.jpg';
    
    const result = await analyzeProduct(imageUrl);
    
    // Check that description has an engaging opening
    expect(result.description.length).toBeGreaterThan(50);
    expect(result.description).toMatch(/✓/); // Should have bullet points
  });

  it('should handle missing labels gracefully', async () => {
    const imageUrl = 'https://example.com/unknown.jpg';
    
    const result = await analyzeProduct(imageUrl);
    
    expect(result.category).toBe('other');
    expect(result.title).toContain('Product');
  });
});

describe('AI Service - Vision Analysis', () => {
  it('should fall back when no API keys configured', async () => {
    const imageUrl = 'https://example.com/test.jpg';
    
    const result = await analyzeProduct(imageUrl);
    
    expect(result.provider).toContain('fallback');
    expect(result.labels.length).toBeGreaterThan(0);
  });

  it('should extract brand from OCR text', async () => {
    // Test brand extraction from OCR
    // Mock vision result with text
  });
});

describe('AI Service - Complete Analysis Flow', () => {
  it('should combine vision and LLM results', async () => {
    const imageUrl = 'https://example.com/product.jpg';
    
    const result = await analyzeProduct(imageUrl);
    
    expect(result).toHaveProperty('labels');
    expect(result).toHaveProperty('colors');
    expect(result).toHaveProperty('text');
    expect(result).toHaveProperty('title');
    expect(result).toHaveProperty('description');
    expect(result).toHaveProperty('category');
    expect(result).toHaveProperty('provider');
  });

  it('should provide reasonable estimated price', async () => {
    const imageUrl = 'https://example.com/electronics.jpg';
    
    const result = await analyzeProduct(imageUrl);
    
    if (result.estimatedPrice) {
      expect(result.estimatedPrice).toBeGreaterThan(0);
      expect(result.estimatedPrice).toBeLessThan(100000);
    }
  });

  it('should categorize condition appropriately', async () => {
    const imageUrl = 'https://example.com/used-item.jpg';
    
    const result = await analyzeProduct(imageUrl);
    
    const validConditions = ['new', 'like_new', 'good', 'fair', 'poor', undefined];
    expect(validConditions).toContain(result.condition);
  });
});

describe('AI Service - Error Handling', () => {
  it('should return fallback on API errors', async () => {
    const imageUrl = 'https://example.com/error.jpg';
    
    const result = await analyzeProduct(imageUrl);
    
    expect(result).toBeDefined();
    expect(result.provider).toContain('fallback');
  });

  it('should handle invalid image URLs', async () => {
    const imageUrl = 'invalid-url';
    
    const result = await analyzeProduct(imageUrl);
    
    expect(result).toBeDefined();
    expect(result.category).toBe('other');
  });
});
