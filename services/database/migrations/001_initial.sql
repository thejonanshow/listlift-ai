CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    image_url TEXT NOT NULL,
    thumbnail_url TEXT,
    
    -- AI Analysis
    ai_raw_data JSONB DEFAULT '{}',
    vision_labels JSONB DEFAULT '[]',
    vision_provider TEXT,
    
    -- Product Info
    title TEXT,
    description TEXT,
    brand TEXT,
    category TEXT,
    condition TEXT CHECK (condition IN ('new', 'like_new', 'good', 'fair', 'poor')),
    size TEXT,
    color TEXT,
    
    -- Pricing
    our_price DECIMAL(10,2),
    pricing_guidance JSONB DEFAULT '{}',
    
    -- Status
    status TEXT DEFAULT 'uploaded' CHECK (status IN ('uploaded', 'analyzing', 'ready', 'listed', 'sold')),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE listings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    platform TEXT NOT NULL CHECK (platform IN ('ebay', 'facebook')),
    platform_listing_id TEXT,
    listing_url TEXT,
    status TEXT DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'sold', 'ended')),
    platform_data JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_products_status ON products(status);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_listings_product ON listings(product_id);
