import pg from 'pg';
import { config } from './config.js';

const { Pool } = pg;

// Use connection string if available (for Neon), otherwise use individual params
const pool = config.database.connectionString
  ? new Pool({
      connectionString: config.database.connectionString,
      ssl: { rejectUnauthorized: false }, // Required for Neon
      max: 20,
      idleTimeoutMillis: 30000,
      connectionTimeoutMillis: 10000, // Increase timeout to 10 seconds
    })
  : new Pool({
      host: config.database.host,
      port: config.database.port,
      database: config.database.database,
      user: config.database.user,
      password: config.database.password,
      max: 20,
      idleTimeoutMillis: 30000,
      connectionTimeoutMillis: 10000,
    });

pool.on('error', (err) => {
  console.error('Unexpected database pool error:', err);
});

// Monitor connections in development
if (process.env.NODE_ENV === 'development') {
  pool.on('connect', () => {
    console.log('📊 New database connection established');
  });
  
  pool.on('remove', () => {
    console.log('📊 Database connection removed from pool');
  });
}

interface Product {
  id: string;
  image_url: string;
  thumbnail_url?: string;
  ai_raw_data?: any;
  vision_labels?: any[];
  vision_provider?: string;
  title?: string;
  description?: string;
  brand?: string;
  category?: string;
  condition?: string;
  size?: string;
  color?: string;
  our_price?: number;
  pricing_guidance?: any;
  status: string;
  created_at: Date;
  updated_at: Date;
}

export const db = {
  async query(text: string, params?: any[]) {
    try {
      const start = Date.now();
      const res = await pool.query(text, params);
      const duration = Date.now() - start;
      if (process.env.NODE_ENV === 'development') {
        console.log('Executed query', { text: text.substring(0, 80) + '...', duration, rows: res.rowCount });
      }
      return res;
    } catch (error) {
      console.error('Database query error:', error);
      throw error;
    }
  },

  async healthCheck(): Promise<boolean> {
    try {
      await pool.query('SELECT 1');
      return true;
    } catch (error) {
      console.error('Database health check failed:', error);
      return false;
    }
  },

  async close(): Promise<void> {
    console.log('Closing database connection pool...');
    await pool.end();
    console.log('✅ Database pool closed');
  },

  getPoolStats() {
    return {
      total: pool.totalCount,
      idle: pool.idleCount,
      waiting: pool.waitingCount
    };
  },

  async createProduct(data: Partial<Product>): Promise<Product> {
    const result = await this.query(
      `INSERT INTO products (image_url, thumbnail_url, status)
       VALUES ($1, $2, $3)
       RETURNING *`,
      [data.image_url, data.thumbnail_url, data.status || 'uploaded']
    );
    return result.rows[0];
  },

  async getProducts(): Promise<Product[]> {
    const result = await this.query(
      'SELECT * FROM products ORDER BY created_at DESC'
    );
    return result.rows;
  },

  async getProduct(id: string): Promise<Product | null> {
    const result = await this.query(
      'SELECT * FROM products WHERE id = $1',
      [id]
    );
    return result.rows[0] || null;
  },

  async updateProduct(id: string, data: Partial<Product>): Promise<Product | null> {
    const fields = Object.keys(data);
    const values = Object.values(data);
    
    if (fields.length === 0) {
      return this.getProduct(id);
    }

    // Convert JSON fields to proper format for PostgreSQL
    const processedValues = values.map((value, idx) => {
      const field = fields[idx];
      if (field === 'ai_raw_data' || field === 'vision_labels' || field === 'pricing_guidance') {
        return value === null || value === undefined ? null : JSON.stringify(value);
      }
      return value;
    });

    const setClause = fields
      .map((field, idx) => `${field} = $${idx + 2}`)
      .join(', ');

    const result = await this.query(
      `UPDATE products 
       SET ${setClause}, updated_at = NOW()
       WHERE id = $1
       RETURNING *`,
      [id, ...processedValues]
    );
    
    return result.rows[0] || null;
  },

  async deleteProduct(id: string): Promise<void> {
    await this.query('DELETE FROM products WHERE id = $1', [id]);
  },

  async initializeSchema(): Promise<void> {
    try {
      await this.query(`
        CREATE TABLE IF NOT EXISTS products (
          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
          image_url TEXT NOT NULL,
          thumbnail_url TEXT,
          ai_raw_data JSONB DEFAULT '{}',
          vision_labels JSONB DEFAULT '[]',
          vision_provider TEXT,
          title TEXT,
          description TEXT,
          brand TEXT,
          category TEXT,
          condition TEXT CHECK (condition IN ('new', 'like_new', 'good', 'fair', 'poor')),
          size TEXT,
          color TEXT,
          our_price DECIMAL(10,2),
          pricing_guidance JSONB DEFAULT '{}',
          status TEXT DEFAULT 'uploaded' CHECK (status IN ('uploaded', 'analyzing', 'ready', 'listed', 'sold')),
          created_at TIMESTAMP DEFAULT NOW(),
          updated_at TIMESTAMP DEFAULT NOW()
        );

        CREATE INDEX IF NOT EXISTS idx_products_status ON products(status);
        CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
        CREATE INDEX IF NOT EXISTS idx_products_created_at ON products(created_at DESC);
        CREATE INDEX IF NOT EXISTS idx_products_updated_at ON products(updated_at DESC);
      `);
      console.log('✅ Database schema initialized');
    } catch (error) {
      console.error('❌ Failed to initialize database schema:', error);
      throw error;
    }
  }
};

// Initialize schema on startup with retry logic
let retryCount = 0;
const maxRetries = 3;

async function initWithRetry() {
  try {
    await db.initializeSchema();
  } catch (err) {
    console.error('Failed to initialize database schema (attempt ' + (retryCount + 1) + '/' + maxRetries + '):', err);
    retryCount++;
    
    if (retryCount < maxRetries) {
      console.log('⏳ Retrying in 2 seconds...');
      setTimeout(initWithRetry, 2000);
    } else {
      console.warn('⚠️  Application running without database after ' + maxRetries + ' attempts');
      console.warn('⚠️  Please check your DATABASE_URL and database connectivity');
    }
  }
}

initWithRetry();
