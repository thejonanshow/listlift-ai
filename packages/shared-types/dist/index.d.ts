export interface Product {
    id: string;
    image_url: string;
    thumbnail_url?: string;
    ai_raw_data: Record<string, any>;
    vision_labels: VisionLabel[];
    vision_provider?: string;
    title?: string;
    description?: string;
    brand?: string;
    category?: string;
    condition?: 'new' | 'like_new' | 'good' | 'fair' | 'poor';
    size?: string;
    color?: string;
    our_price?: number;
    pricing_guidance?: PricingGuidance;
    status: 'uploaded' | 'analyzing' | 'ready' | 'listed' | 'sold';
    created_at: Date;
    updated_at: Date;
}
export interface Listing {
    id: string;
    product_id: string;
    platform: 'ebay' | 'facebook';
    platform_listing_id?: string;
    listing_url?: string;
    status: 'draft' | 'published' | 'sold' | 'ended';
    platform_data: Record<string, any>;
    created_at: Date;
    updated_at: Date;
}
export interface VisionLabel {
    label: string;
    confidence: number;
}
export interface VisionResult {
    labels: VisionLabel[];
    text: string[];
    colors: string[];
    provider: string;
}
export interface LLMResult {
    title: string;
    description: string;
    category: string;
    brand?: string;
    provider: string;
}
export interface PricingGuidance {
    suggested_price: number;
    confidence: number;
}
export interface ApiResponse<T> {
    success: boolean;
    data?: T;
    error?: {
        message: string;
        code: string;
    };
}
//# sourceMappingURL=index.d.ts.map