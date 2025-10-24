import { Request, Response, NextFunction } from 'express';
import { AppDataSource } from '@/config/database';
import { Servico } from '@/models/entities/Servico';
import { AuthRequest } from './auth';
import { logger } from '@/utils/logger';

interface ServiceRequest extends AuthRequest {
  service?: Servico;
}

export const checkServiceOwnership = async (
  req: ServiceRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    // Validate authentication
    if (!req.user) {
      return res.status(401).json({
        error: {
          code: 'UNAUTHENTICATED',
          message: 'Authentication required',
        },
      });
    }

    // Validate service ID
    const serviceId = parseInt(req.params.id);
    if (!serviceId || isNaN(serviceId) || serviceId <= 0) {
      return res.status(400).json({
        error: {
          code: 'INVALID_SERVICE_ID',
          message: 'Valid service ID is required',
        },
      });
    }

    const userId = req.user.id;

    // Find service with minimal data for ownership check
    const service = await AppDataSource.getRepository(Servico)
      .createQueryBuilder('s')
      .select(['s.id', 's.clienteId', 's.prestadorId'])
      .where('s.id = :serviceId', { serviceId })
      .getOne();

    if (!service) {
      logger.warn('Service not found for ownership check', { serviceId, userId });
      return res.status(404).json({
        error: {
          code: 'SERVICE_NOT_FOUND',
          message: 'Service not found',
        },
      });
    }

    // Check ownership (client or provider)
    const isOwner = service.clienteId === userId || service.prestadorId === userId;
    if (!isOwner) {
      logger.warn('Ownership check failed', {
        serviceId,
        userId,
        clienteId: service.clienteId,
        prestadorId: service.prestadorId,
      });
      
      return res.status(403).json({
        error: {
          code: 'ACCESS_DENIED',
          message: 'You do not have permission to access this service',
        },
      });
    }

    // Add service info to request for downstream use
    req.service = service;
    next();
  } catch (error: any) {
    logger.error('Ownership check failed', {
      error: error.message,
      serviceId: req.params.id,
      userId: req.user?.id,
    });
    
    res.status(500).json({
      error: {
        code: 'OWNERSHIP_CHECK_ERROR',
        message: 'Failed to verify service ownership',
      },
    });
  }
};

export const checkClientOwnership = async (
  req: AuthRequest,
  res: Response,
  next: NextFunction
) => {
  try {
    if (!req.user) {
      return res.status(401).json({
        error: { code: 'UNAUTHENTICATED', message: 'Authentication required' },
      });
    }

    const serviceId = parseInt(req.params.id);
    if (!serviceId || isNaN(serviceId)) {
      return res.status(400).json({
        error: { code: 'INVALID_ID', message: 'Valid service ID required' },
      });
    }

    const service = await AppDataSource.getRepository(Servico)
      .findOne({ where: { id: serviceId }, select: ['id', 'clienteId'] });

    if (!service) {
      return res.status(404).json({
        error: { code: 'NOT_FOUND', message: 'Service not found' },
      });
    }

    if (service.clienteId !== req.user.id) {
      return res.status(403).json({
        error: { code: 'FORBIDDEN', message: 'Client access only' },
      });
    }

    next();
  } catch (error: any) {
    logger.error('Client ownership check failed', { error: error.message });
    res.status(500).json({
      error: { code: 'CHECK_ERROR', message: 'Ownership check failed' },
    });
  }
};
