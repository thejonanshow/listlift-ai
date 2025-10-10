import { Request, Response, NextFunction } from 'express';
import { AppError } from '../validation.js';

/**
 * Simple API key authentication middleware
 * For MVP - will be replaced with JWT/OAuth in production
 */
export function requireAuth(req: Request, res: Response, next: NextFunction) {
  const apiKey = req.headers['x-api-key'];
  
  // If no API_KEY is configured, skip authentication (development mode)
  if (!process.env.API_KEY) {
    console.warn('⚠️  No API_KEY configured - authentication disabled');
    return next();
  }
  
  if (!apiKey || apiKey !== process.env.API_KEY) {
    throw new AppError(401, 'Unauthorized - Invalid or missing API key');
  }
  
  next();
}

/**
 * Optional authentication - doesn't block if not configured
 * Useful for gradual rollout
 */
export function optionalAuth(req: Request, res: Response, next: NextFunction) {
  const apiKey = req.headers['x-api-key'];
  
  if (process.env.API_KEY && apiKey && apiKey === process.env.API_KEY) {
    (req as any).authenticated = true;
  } else {
    (req as any).authenticated = false;
  }
  
  next();
}

/**
 * Check if request is authenticated
 */
export function isAuthenticated(req: Request): boolean {
  return !!(req as any).authenticated;
}
