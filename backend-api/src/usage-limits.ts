// API Usage Limits Configuration
// All limits are for FREE TIER usage per month

export const API_LIMITS = {
  // Google Cloud Vision API
  google_vision: {
    free_tier_limit: 1000, // 1,000 free calls per month
    cost_per_1000_after: 1.50, // $1.50 per 1,000 after free tier
    reset_day: 1, // Resets on 1st of month
  },

  // Anthropic Claude API
  anthropic: {
    free_tier_limit: 3333, // Budget limit: $50 budget / $0.015 per call = 3,333 calls
    estimated_cost_per_call: 0.015, // ~$0.015 per image analysis
    monthly_budget: 50, // Set your monthly budget in dollars
    reset_day: 1,
  },

  // Cloudinary
  cloudinary: {
    free_tier_limit: 25000, // 25,000 images per month
    storage_limit_gb: 25, // 25 GB storage
    bandwidth_limit_gb: 25, // 25 GB bandwidth
    reset_day: 1,
  },

  // Azure Computer Vision
  azure_vision: {
    free_tier_limit: 5000, // 5,000 free transactions per month
    cost_per_1000_after: 1.00, // $1.00 per 1,000 after
    reset_day: 1,
  },

  // Gemini API (Google)
  gemini: {
    free_tier_limit: 60, // 60 requests per minute (RPM)
    daily_limit: 1500, // 1,500 requests per day
    reset_day: 1,
  },

  // Groq API
  groq: {
    free_tier_limit: 14400, // Requests per day (free tier)
    tokens_per_day: 1000000, // 1M tokens per day
    reset_day: 1,
  }
};

// Safety thresholds (stop before hitting actual limit)
export const SAFETY_MARGIN = 0.9; // Stop at 90% of limit

// Emergency shutdown threshold
export const EMERGENCY_THRESHOLD = 0.95; // Hard stop at 95%

export function getSafeLimit(service: keyof typeof API_LIMITS): number {
  const limit = API_LIMITS[service].free_tier_limit;
  return Math.floor(limit * SAFETY_MARGIN);
}

export function getEmergencyLimit(service: keyof typeof API_LIMITS): number {
  const limit = API_LIMITS[service].free_tier_limit;
  return Math.floor(limit * EMERGENCY_THRESHOLD);
}
