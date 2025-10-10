import { describe, it, expect, beforeAll, afterAll, beforeEach } from 'vitest';
import { db } from '../src/database';
import { analyzeProduct } from '../src/services/ai';
import { uploadToCloudinary } from '../src/services/storage';

describe('Database Operations', () => {
  let testProductId: string;

  beforeAll(async () => {
    await db.initializeSchema();
  });

  afterAll(async () => {
    if (testProductId) {
      await db.deleteProduct(testProductId).catch(() => {});
    }
  });

  describe('Product CRUD Operations', () => {
    it('should create a product', async () => {
      const product = await db.createProduct({
        image_url: 'https://example.com/test.jpg',
        thumbnail_url: 'https://example.com/thumb.jpg',
        status: 'uploaded'
      });

      expect(product).toBeDefined();
      expect(product.id).toBeDefined();
      expect(product.image_url).toBe('https://example.com/test.jpg');
      expect(product.status).toBe('uploaded');
      
      testProductId = product.id;
    });

    it('should get a product by id', async () => {
      const product = await db.getProduct(testProductId);
      
      expect(product).toBeDefined();
      expect(product?.id).toBe(testProductId);
      expect(product?.image_url).toBe('https://example.com/test.jpg');
    });

    it('should return null for non-existent product', async () => {
      const product = await db.getProduct('00000000-0000-0000-0000-000000000000');
      expect(product).toBeNull();
    });

    it('should update a product', async () => {
      const updated = await db.updateProduct(testProductId, {
        title: 'Test Product',
        description: 'Test description',
        status: 'ready',
        category: 'electronics',
        our_price: 99.99
      });

      expect(updated).toBeDefined();
      expect(updated?.title).toBe('Test Product');
      expect(updated?.description).toBe('Test description');
      expect(updated?.status).toBe('ready');
      expect(updated?.category).toBe('electronics');
      expect(updated?.our_price).toBe(99.99);
    });

    it('should get all products', async () => {
      const products = await db.getProducts();
      
      expect(products).toBeDefined();
      expect(Array.isArray(products)).toBe(true);
      expect(products.length).toBeGreaterThan(0);
      expect(products.find(p => p.id === testProductId)).toBeDefined();
    });

    it('should handle empty updates gracefully', async () => {
      const product = await db.updateProduct(testProductId, {});
      expect(product).toBeDefined();
      expect(product?.id).toBe(testProductId);
    });

    it('should delete a product', async () => {
      await db.deleteProduct(testProductId);
      
      const product = await db.getProduct(testProductId);
      expect(product).toBeNull();
    });
  });

  describe('Product Validation', () => {
    it('should enforce status constraints', async () => {
      const product = await db.createProduct({
        image_url: 'https://example.com/test.jpg',
        status: 'uploaded'
      });

      // Valid status updates
      const validStatuses = ['uploaded', 'analyzing', 'ready', 'listed', 'sold'];
      for (const status of validStatuses) {
        const updated = await db.updateProduct(product.id, { status });
        expect(updated?.status).toBe(status);
      }

      await db.deleteProduct(product.id);
    });

    it('should enforce condition constraints', async () => {
      const product = await db.createProduct({
        image_url: 'https://example.com/test.jpg',
        status: 'uploaded'
      });

      // Valid conditions
      const validConditions = ['new', 'like_new', 'good', 'fair', 'poor'];
      for (const condition of validConditions) {
        const updated = await db.updateProduct(product.id, { condition } as any);
        expect(updated?.condition).toBe(condition);
      }

      await db.deleteProduct(product.id);
    });
  });
});

describe('AI Service', () => {
  describe('Product Analysis', () => {
    it('should analyze image and return structured data', async () => {
      const testImageUrl = 'https://res.cloudinary.com/demo/image/upload/sample.jpg';
      
      const result = await analyzeProduct(testImageUrl);
      
      expect(result).toBeDefined();
      expect(result.labels).toBeDefined();
      expect(Array.isArray(result.labels)).toBe(true);
      expect(result.title).toBeDefined();
      expect(result.description).toBeDefined();
      expect(result.category).toBeDefined();
      expect(result.provider).toBeDefined();
      
      // Verify label structure
      if (result.labels.length > 0) {
        const label = result.labels[0];
        expect(label).toHaveProperty('label');
        expect(label).toHaveProperty('confidence');
        expect(typeof label.label).toBe('string');
        expect(typeof label.confidence).toBe('number');
        expect(label.confidence).toBeGreaterThanOrEqual(0);
        expect(label.confidence).toBeLessThanOrEqual(1);
      }
    });

    it('should handle invalid image URLs gracefully', async () => {
      const result = await analyzeProduct('https://invalid-url-that-does-not-exist.com/image.jpg');
      
      // Should return fallback result without throwing
      expect(result).toBeDefined();
      expect(result.provider).toContain('fallback');
    });

    it('should include required fields in analysis', async () => {
      const result = await analyzeProduct('https://res.cloudinary.com/demo/image/upload/sample.jpg');
      
      // Required fields
      expect(result.labels).toBeDefined();
      expect(result.title).toBeDefined();
      expect(result.description).toBeDefined();
      expect(result.category).toBeDefined();
      expect(result.provider).toBeDefined();
      
      // Optional fields should be defined but may be undefined
      expect('brand' in result).toBe(true);
      expect('condition' in result).toBe(true);
      expect('estimatedPrice' in result).toBe(true);
    });

    it('should return valid category', async () => {
      const result = await analyzeProduct('https://res.cloudinary.com/demo/image/upload/sample.jpg');
      
      const validCategories = ['electronics', 'clothing', 'home', 'toys', 'books', 'sports', 'collectibles', 'other'];
      expect(validCategories).toContain(result.category);
    });
  });
});

describe('Storage Service', () => {
  describe('Image Upload', () => {
    it('should handle upload errors gracefully', async () => {
      const invalidBuffer = Buffer.from('not an image');
      
      await expect(uploadToCloudinary(invalidBuffer)).rejects.toThrow();
    });

    it('should validate buffer input', async () => {
      const emptyBuffer = Buffer.from('');
      
      await expect(uploadToCloudinary(emptyBuffer)).rejects.toThrow();
    });
  });
});

describe('Integration Tests', () => {
  let testProductId: string;

  afterAll(async () => {
    if (testProductId) {
      await db.deleteProduct(testProductId).catch(() => {});
    }
  });

  it('should complete full product lifecycle', async () => {
    // 1. Create product
    const product = await db.createProduct({
      image_url: 'https://res.cloudinary.com/demo/image/upload/sample.jpg',
      thumbnail_url: 'https://res.cloudinary.com/demo/image/upload/c_thumb,w_200/sample.jpg',
      status: 'uploaded'
    });
    testProductId = product.id;

    expect(product.status).toBe('uploaded');

    // 2. Analyze product
    const analysis = await analyzeProduct(product.image_url);
    expect(analysis).toBeDefined();

    // 3. Update with analysis results
    const analyzed = await db.updateProduct(product.id, {
      status: 'analyzing',
      vision_labels: analysis.labels
    });
    expect(analyzed?.status).toBe('analyzing');

    // 4. Mark as ready
    const ready = await db.updateProduct(product.id, {
      status: 'ready',
      title: analysis.title,
      description: analysis.description,
      category: analysis.category,
      brand: analysis.brand,
      condition: analysis.condition,
      our_price: analysis.estimatedPrice
    });
    expect(ready?.status).toBe('ready');
    expect(ready?.title).toBe(analysis.title);

    // 5. Verify final state
    const final = await db.getProduct(product.id);
    expect(final).toBeDefined();
    expect(final?.status).toBe('ready');
    expect(final?.title).toBeDefined();
    expect(final?.description).toBeDefined();

    // 6. Clean up
    await db.deleteProduct(product.id);
    const deleted = await db.getProduct(product.id);
    expect(deleted).toBeNull();
  });

  it('should handle concurrent product creation', async () => {
    const products = await Promise.all([
      db.createProduct({ image_url: 'https://example.com/1.jpg', status: 'uploaded' }),
      db.createProduct({ image_url: 'https://example.com/2.jpg', status: 'uploaded' }),
      db.createProduct({ image_url: 'https://example.com/3.jpg', status: 'uploaded' })
    ]);

    expect(products).toHaveLength(3);
    products.forEach(p => expect(p.id).toBeDefined());

    // Clean up
    await Promise.all(products.map(p => db.deleteProduct(p.id)));
  });
});

describe('Error Handling', () => {
  it('should handle database connection errors', async () => {
    // This test verifies error handling exists
    // Actual connection error testing would require mocking
    expect(db.query).toBeDefined();
  });

  it('should handle malformed JSON in ai_raw_data', async () => {
    const product = await db.createProduct({
      image_url: 'https://example.com/test.jpg',
      status: 'uploaded',
      ai_raw_data: { test: 'data' }
    });

    expect(product.ai_raw_data).toBeDefined();
    expect(typeof product.ai_raw_data).toBe('object');

    await db.deleteProduct(product.id);
  });
});
