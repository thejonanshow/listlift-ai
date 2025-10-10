import rateLimit from 'express-rate-limit';

/**
 * Rate limiter for upload endpoints
 * Prevents abuse of expensive operations (storage + AI processing)
 */
export const uploadLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 10, // Max 10 uploads per 15 minutes per IP
  message: {
    error: 'Too many uploads from this IP, please try again later',
    retryAfter: '15 minutes'
  },
  standardHeaders: true, // Return rate limit info in `RateLimit-*` headers
  legacyHeaders: false, // Disable `X-RateLimit-*` headers
  handler: (req, res) => {
    res.status(429).json({
      error: 'Too many uploads from this IP, please try again later',
      retryAfter: '15 minutes'
    });
  }
});

/**
 * General API rate limiter
 * More permissive for read operations
 */
export const apiLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // Max 100 requests per 15 minutes per IP
  message: {
    error: 'Too many requests from this IP, please try again later',
    retryAfter: '15 minutes'
  },
  standardHeaders: true,
  legacyHeaders: false,
  // Skip rate limiting for health checks
  skip: (req) => req.path === '/health',
  handler: (req, res) => {
    res.status(429).json({
      error: 'Too many requests from this IP, please try again later',
      retryAfter: '15 minutes'
    });
  }
});

/**
 * Strict rate limiter for expensive AI operations
 * Use for endpoints that trigger AI analysis
 */
export const aiLimiter = rateLimit({
  windowMs: 60 * 60 * 1000, // 1 hour
  max: 20, // Max 20 AI analyses per hour per IP
  message: {
    error: 'AI analysis limit reached, please try again later',
    retryAfter: '1 hour'
  },
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => {
    res.status(429).json({
      error: 'AI analysis limit reached, please try again later',
      retryAfter: '1 hour'
    });
  }
});
