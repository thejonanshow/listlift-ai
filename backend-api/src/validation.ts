import { z } from 'zod';

/**
 * Validation schemas for API inputs
 */

export const updateProductSchema = z.object({
  title: z.string().min(1).max(200).optional(),
  description: z.string().min(1).max(5000).optional(),
  category: z.enum([
    'electronics',
    'clothing', 
    'home',
    'toys',
    'books',
    'sports',
    'collectibles',
    'other'
  ]).optional(),
  condition: z.enum([
    'new',
    'like_new',
    'good',
    'fair',
    'poor'
  ]).optional(),
  brand: z.string().max(100).optional(),
  our_price: z.number().positive().max(999999.99).optional(),
  size: z.string().max(50).optional(),
  color: z.string().max(50).optional()
}).strict(); // Reject unknown fields

export const productIdSchema = z.string().uuid();

/**
 * Validation middleware factory
 */
export function validateBody<T extends z.ZodType>(schema: T) {
  return (req: any, res: any, next: any) => {
    try {
      req.validatedBody = schema.parse(req.body);
      next();
    } catch (error) {
      if (error instanceof z.ZodError) {
        return res.status(400).json({
          error: 'Validation failed',
          details: error.errors.map(err => ({
            field: err.path.join('.'),
            message: err.message
          }))
        });
      }
      next(error);
    }
  };
}

export function validateParams<T extends z.ZodType>(schema: T) {
  return (req: any, res: any, next: any) => {
    try {
      req.validatedParams = schema.parse(req.params);
      next();
    } catch (error) {
      if (error instanceof z.ZodError) {
        return res.status(400).json({
          error: 'Invalid parameters',
          details: error.errors.map(err => ({
            field: err.path.join('.'),
            message: err.message
          }))
        });
      }
      next(error);
    }
  };
}

/**
 * Custom error class for application errors
 */
export class AppError extends Error {
  constructor(
    public statusCode: number,
    message: string,
    public isOperational = true
  ) {
    super(message);
    this.name = 'AppError';
    Error.captureStackTrace(this, this.constructor);
  }
}

/**
 * Global error handler middleware
 */
export function errorHandler(error: Error, req: any, res: any, next: any) {
  // Log all errors
  console.error('Error occurred:', {
    name: error.name,
    message: error.message,
    stack: error.stack,
    path: req.path,
    method: req.method
  });

  // Handle known application errors
  if (error instanceof AppError) {
    return res.status(error.statusCode).json({
      error: error.message
    });
  }

  // Handle Zod validation errors (shouldn't reach here due to middleware, but just in case)
  if (error instanceof z.ZodError) {
    return res.status(400).json({
      error: 'Validation failed',
      details: error.errors
    });
  }

  // Handle multer file upload errors
  if (error.name === 'MulterError') {
    return res.status(400).json({
      error: 'File upload error',
      message: error.message
    });
  }

  // Default to 500 server error - don't expose internal details
  res.status(500).json({
    error: 'An unexpected error occurred'
  });
}
