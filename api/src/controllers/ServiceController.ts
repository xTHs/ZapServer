import { Response } from 'express';
import { ServiceService } from '@/services/ServiceService';
import { AuthRequest } from '@/middlewares/auth';
import { logger } from '@/utils/logger';
import { successResponse, errorResponse, paginatedResponse } from '@/utils/response';

export class ServiceController {
  private serviceService = new ServiceService();

  search = async (req: AuthRequest, res: Response) => {
    try {
      // Use query params for GET request instead of body
      const searchParams = {
        ...req.query,
        page: parseInt(req.query.page as string) || 1,
        pageSize: parseInt(req.query.pageSize as string) || 20,
        categoria_id: req.query.categoria_id
          ? parseInt(req.query.categoria_id as string)
          : undefined,
        lat: req.query.lat ? parseFloat(req.query.lat as string) : undefined,
        lon: req.query.lon ? parseFloat(req.query.lon as string) : undefined,
        raio_km: req.query.raio_km ? parseFloat(req.query.raio_km as string) : undefined,
      };

      const userId = req.user?.id;
      const userType = req.user?.tipo;
      const result = await this.serviceService.search(searchParams, userId, userType);
      
      // Sempre retornar array de dados
      const services = result.data || result;
      res.json(successResponse(services));
    } catch (error: any) {
      logger.error('Service search failed', { error: error.message, query: req.query });

      const statusCode = error.statusCode || 400;
      res.status(statusCode).json({
        error: {
          code: error.code || 'SEARCH_ERROR',
          message: error.message || 'Search failed',
        },
      });
    }
  };

  getById = async (req: AuthRequest, res: Response) => {
    try {
      const id = parseInt(req.params.id);

      if (!id || isNaN(id) || id <= 0) {
        return res.status(400).json({
          error: {
            code: 'INVALID_ID',
            message: 'Valid service ID is required',
          },
        });
      }

      const service = await this.serviceService.getById(id);
      res.json(successResponse(service));
    } catch (error: any) {
      logger.error('Failed to get service by ID', { error: error.message, id: req.params.id });

      const statusCode = error.statusCode || 404;
      res.status(statusCode).json({
        error: {
          code: error.code || 'RESOURCE_NOT_FOUND',
          message: error.message || 'Service not found',
        },
      });
    }
  };

  create = async (req: AuthRequest, res: Response) => {
    try {
      const userId = req.user!.id;
      const serviceData = req.body;

      // Basic validation
      if (!serviceData.titulo || !serviceData.categoria_id) {
        return res.status(400).json({
          error: {
            code: 'MISSING_REQUIRED_FIELDS',
            message: 'Title and category are required',
          },
        });
      }

      const service = await this.serviceService.create(serviceData, userId);

      logger.info('Service created successfully', { serviceId: service.id, userId });
      res.status(201).json(successResponse(service));
    } catch (error: any) {
      logger.error('Service creation failed', { error: error.message, userId: req.user?.id });

      const statusCode = error.statusCode || 400;
      res.status(statusCode).json({
        error: {
          code: error.code || 'CREATION_ERROR',
          message: error.message || 'Failed to create service',
        },
      });
    }
  };

  getCarousel = async (req: AuthRequest, res: Response) => {
    try {
      const services = await this.serviceService.getCarousel();
      res.json(successResponse(services));
    } catch (error: any) {
      logger.error('Failed to get carousel services', { error: error.message });

      res.status(500).json({
        error: {
          code: 'CAROUSEL_ERROR',
          message: 'Failed to load featured services',
        },
      });
    }
  };

  update = async (req: AuthRequest, res: Response) => {
    try {
      const id = parseInt(req.params.id);
      const userId = req.user!.id;

      if (!id || isNaN(id) || id <= 0) {
        return res.status(400).json({
          error: {
            code: 'INVALID_ID',
            message: 'Valid service ID is required',
          },
        });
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

      const service = await this.serviceService.update(id, updateData, userId);

      logger.info('Service updated successfully', { serviceId: id, userId });
      res.json(successResponse(service));
    } catch (error: any) {
      logger.error('Service update failed', {
        error: error.message,
        id: req.params.id,
        userId: req.user?.id,
      });

      const statusCode = error.statusCode || 400;
      res.status(statusCode).json({
        error: {
          code: error.code || 'UPDATE_ERROR',
          message: error.message || 'Failed to update service',
        },
      });
    }
  };

  updateStatus = async (req: AuthRequest, res: Response) => {
    try {
      const id = parseInt(req.params.id);
      const { status } = req.body;
      const userId = req.user?.id;

      if (!id || isNaN(id) || id <= 0) {
        return res.status(400).json({
          error: {
            code: 'INVALID_ID',
            message: 'Valid service ID is required',
          },
        });
      }

      if (!status) {
        return res.status(400).json({
          error: {
            code: 'MISSING_STATUS',
            message: 'Status is required',
          },
        });
      }

      const service = await this.serviceService.updateStatus(id, status, userId);

      logger.info('Service status updated successfully', { serviceId: id, status });
      res.json(successResponse(service));
    } catch (error: any) {
      logger.error('Service status update failed', {
        error: error.message,
        id: req.params.id,
      });

      const statusCode = error.statusCode || 400;
      res.status(statusCode).json({
        error: {
          code: error.code || 'UPDATE_STATUS_ERROR',
          message: error.message || 'Failed to update service status',
        },
      });
    }
  };

  delete = async (req: AuthRequest, res: Response) => {
    try {
      const id = parseInt(req.params.id);
      const userId = req.user!.id;

      if (!id || isNaN(id) || id <= 0) {
        return res.status(400).json({
          error: {
            code: 'INVALID_ID',
            message: 'Valid service ID is required',
          },
        });
      }

      await this.serviceService.delete(id, userId);

      logger.info('Service deleted successfully', { serviceId: id, userId });
      res.status(204).send();
    } catch (error: any) {
      logger.error('Service deletion failed', {
        error: error.message,
        id: req.params.id,
        userId: req.user?.id,
      });

      const statusCode = error.statusCode || 400;
      res.status(statusCode).json({
        error: {
          code: error.code || 'DELETE_ERROR',
          message: error.message || 'Failed to delete service',
        },
      });
    }
  };
}
