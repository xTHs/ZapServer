import { Request, Response, NextFunction } from 'express';
import { ServiceService } from '@/services/ServiceService';
import { AuthRequest } from '@/middlewares/auth';
import { logger } from '@/utils/logger';
import { successResponse, paginatedResponse } from '@/utils/response';
import { ValidationError } from '@/shared/errors';

export class ServiceController {
  private serviceService = new ServiceService();

  search = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const searchParams = {
        ...req.query,
        page: parseInt(req.query.page as string) || 1,
        pageSize: parseInt(req.query.pageSize as string) || 20,
        categoria_id: req.query.categoria_id ? parseInt(req.query.categoria_id as string) : undefined,
        lat: req.query.lat ? parseFloat(req.query.lat as string) : undefined,
        lon: req.query.lon ? parseFloat(req.query.lon as string) : undefined,
        raio_km: req.query.raio_km ? parseFloat(req.query.raio_km as string) : undefined,
      };

      const result = await this.serviceService.search(searchParams);
      
      if (result.data) {
        res.json(paginatedResponse(result.data, result.page, result.pageSize, result.total));
      } else {
        res.json(successResponse(result));
      }
    } catch (error) {
      next(error);
    }
  };

  getById = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const id = parseInt(req.params.id);
      if (!id || isNaN(id) || id <= 0) {
        throw new ValidationError('Valid service ID is required');
      }

      const service = await this.serviceService.getById(id);
      res.json(successResponse(service));
    } catch (error) {
      next(error);
    }
  };

  create = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const service = await this.serviceService.create(req.body, req.user!.id);
      logger.info('Service created', { serviceId: service.id, userId: req.user!.id });
      res.status(201).json(successResponse(service));
    } catch (error) {
      next(error);
    }
  };

  getCarousel = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const services = await this.serviceService.getCarousel();
      res.json(successResponse({ services }));
    } catch (error) {
      next(error);
    }
  };

  update = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const id = parseInt(req.params.id);
      if (!id || isNaN(id) || id <= 0) {
        throw new ValidationError('Valid service ID is required');
      }

      const updateData = {
        titulo: req.body.titulo,
        descricao: req.body.descricao,
        categoriaId: req.body.categoria_id,
        enderecoTexto: req.body.endereco_texto,
        latitude: req.body.latitude,
        longitude: req.body.longitude,
        precoEstimado: req.body.preco_estimado,
      };

      const service = await this.serviceService.update(id, updateData, req.user!.id);
      logger.info('Service updated', { serviceId: id, userId: req.user!.id });
      res.json(successResponse(service));
    } catch (error) {
      next(error);
    }
  };

  delete = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const id = parseInt(req.params.id);
      if (!id || isNaN(id) || id <= 0) {
        throw new ValidationError('Valid service ID is required');
      }

      await this.serviceService.delete(id, req.user!.id);
      logger.info('Service deleted', { serviceId: id, userId: req.user!.id });
      res.status(204).send();
    } catch (error) {
      next(error);
    }
  };

  complete = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const id = parseInt(req.params.id);
      if (!id || isNaN(id) || id <= 0) {
        throw new ValidationError('Valid service ID is required');
      }

      const userType = req.user!.tipo === 'prestador' ? 'prestador' : 'cliente';
      const service = await this.serviceService.completeService(id, req.user!.id, userType);
      
      logger.info('Service completed', { serviceId: id, userId: req.user!.id, userType });
      res.json(successResponse(service));
    } catch (error) {
      next(error);
    }
  };

  cancel = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const id = parseInt(req.params.id);
      if (!id || isNaN(id) || id <= 0) {
        throw new ValidationError('Valid service ID is required');
      }

      const userType = req.user!.tipo === 'prestador' ? 'prestador' : 'cliente';
      const reason = req.body.reason || req.body.motivo;
      
      const service = await this.serviceService.cancelService(id, req.user!.id, userType, reason);
      
      logger.info('Service cancelled', { serviceId: id, userId: req.user!.id, userType, reason });
      res.json(successResponse(service));
    } catch (error) {
      next(error);
    }
  };

  getProviderOrders = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const orders = await this.serviceService.getProviderOrders(req.user!.id);
      res.json(successResponse(orders));
    } catch (error) {
      next(error);
    }
  };

  getAvailableOrders = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const page = parseInt(req.query.page as string) || 1;
      const pageSize = parseInt(req.query.pageSize as string) || 20;
      const raioKm = req.query.raio_km ? parseFloat(req.query.raio_km as string) : undefined;
      const categoriaId = req.query.categoria_id ? parseInt(req.query.categoria_id as string) : undefined;

      const result = await this.serviceService.getAvailableOrdersForProvider(
        req.user!.id,
        categoriaId ? [categoriaId] : [],
        req.query.lat ? parseFloat(req.query.lat as string) : undefined,
        req.query.lon ? parseFloat(req.query.lon as string) : undefined,
        raioKm,
        page,
        pageSize
      );

      res.json(paginatedResponse(result.data, result.page, result.pageSize, result.total));
    } catch (error) {
      next(error);
    }
  };

  getRecommendedOrders = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const result = await this.serviceService.getRecommendedOrdersForProvider(
        req.user!.id,
        [],
        req.query.lat ? parseFloat(req.query.lat as string) : undefined,
        req.query.lon ? parseFloat(req.query.lon as string) : undefined
      );

      res.json(successResponse({ orders: result }));
    } catch (error) {
      next(error);
    }
  };
}
