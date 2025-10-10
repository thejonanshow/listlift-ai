/**
 * Test utilities and helpers for consistent testing
 */

export interface MockProduct {
  id: string;
  image_url: string;
  thumbnail_url?: string;
  status: string;
  title?: string;
  description?: string;
  category?: string;
  condition?: string;
  our_price?: number;
  brand?: string;
  vision_labels?: Array<{ label: string; confidence: number }>;
  ai_raw_data?: any;
}

/**
 * Generate a mock product for testing
 */
export function createMockProduct(overrides?: Partial<MockProduct>): MockProduct {
  return {
    id: generateUUID(),
    image_url: 'https://example.com/test-image.jpg',
    thumbnail_url: 'https://example.com/test-thumb.jpg',
    status: 'uploaded',
    ...overrides
  };
}

/**
 * Generate a mock UUID
 */
export function generateUUID(): string {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
    const r = Math.random() * 16 | 0;
    const v = c === 'x' ? r : (r & 0x3 | 0x8);
    return v.toString(16);
  });
}

/**
 * Create a mock image buffer for testing uploads
 */
export function createMockImageBuffer(): Buffer {
  // Create a minimal valid JPEG buffer
  return Buffer.from([
    0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46,
    0x49, 0x46, 0x00, 0x01, 0x01, 0x01, 0x00, 0x48
  ]);
}

/**
 * Mock AI analysis result
 */
export function createMockAIResult(overrides?: any) {
  return {
    labels: [
      { label: 'Product', confidence: 0.95 },
      { label: 'Item', confidence: 0.90 }
    ],
    colors: ['#808080', '#ffffff'],
    text: ['Sample', 'Text'],
    title: 'Test Product - Quality Item',
    description: 'Great product in good condition! Perfect for testing.',
    category: 'other',
    condition: 'good',
    provider: 'test',
    ...overrides
  };
}

/**
 * Wait for a condition to be true
 */
export async function waitFor(
  condition: () => boolean | Promise<boolean>,
  timeout = 5000,
  interval = 100
): Promise<void> {
  const startTime = Date.now();
  
  while (Date.now() - startTime < timeout) {
    if (await condition()) {
      return;
    }
    await new Promise(resolve => setTimeout(resolve, interval));
  }
  
  throw new Error(`Timeout waiting for condition after ${timeout}ms`);
}

/**
 * Mock WebSocket client for testing
 */
export class MockWebSocketClient {
  events: Map<string, any[]> = new Map();
  
  on(event: string, handler: (...args: any[]) => void) {
    if (!this.events.has(event)) {
      this.events.set(event, []);
    }
    this.events.get(event)!.push(handler);
  }
  
  emit(event: string, ...args: any[]) {
    const handlers = this.events.get(event) || [];
    handlers.forEach(handler => handler(...args));
  }
  
  getEmittedEvents(event: string): any[] {
    return this.events.get(event) || [];
  }
}
