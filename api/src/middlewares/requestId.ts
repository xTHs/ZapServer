import { Request, Response, NextFunction } from 'express';
import { randomUUID } from 'crypto';

/**
 * Request ID middleware
 * Generates or uses existing request ID for tracing
 */
export const requestId = (req: Request, res: Response, next: NextFunction) => {
  try {
    // Get existing request ID from headers or generate new one
    const existingId = req.headers['x-request-id'] as string;
    const id = existingId || randomUUID();
    
    // Validate request ID format (basic UUID validation)
    const isValidUUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(id);
    const finalId = isValidUUID ? id : randomUUID();
    
    // Set request ID in request headers for downstream use
    req.headers['x-request-id'] = finalId;
    
    // Set response header for client tracking
    res.setHeader('X-Request-Id', finalId);
    
    // Add to request object for easy access
    (req as any).requestId = finalId;
    
    next();
  } catch (error) {
    // Fallback: generate new UUID if anything fails
    const fallbackId = randomUUID();
    req.headers['x-request-id'] = fallbackId;
    res.setHeader('X-Request-Id', fallbackId);
    (req as any).requestId = fallbackId;
    next();
  }
};

/**
 * Get request ID from request object
 */
export const getRequestId = (req: Request): string => {
  return (req as any).requestId || req.headers['x-request-id'] as string || 'unknown';
};
