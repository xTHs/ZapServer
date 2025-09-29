import { Request, Response } from 'express';
import { ServiceService } from '@/services/ServiceService';
import { AuthRequest } from '@/middlewares/auth';

export class ServiceController {
  private serviceService = new ServiceService();

  search = async (req: Request, res: Response) => {
    try {
      const result = await this.serviceService.search(req.body);
      res.json(result);
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message,
        },
      });
    }
  };

  getById = async (req: Request, res: Response) => {
    try {
      const id = parseInt(req.params.id);
      const service = await this.serviceService.getById(id);
      res.json(service);
    } catch (error: any) {
      res.status(404).json({
        error: {
          code: 'RESOURCE_NOT_FOUND',
          message: error.message,
        },
      });
    }
  };

  create = async (req: AuthRequest, res: Response) => {
    try {
      const service = await this.serviceService.create(req.body, req.user!.id);
      res.status(201).json(service);
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message,
        },
      });
    }
  };

  getCarousel = async (req: Request, res: Response) => {
    try {
      const services = await this.serviceService.getCarousel();
      res.json(services);
    } catch (error: any) {
      res.status(500).json({
        error: {
          code: 'INTERNAL',
          message: 'Erro interno do servidor',
        },
      });
    }
  };

  update = async (req: AuthRequest, res: Response) => {
    try {
      const id = parseInt(req.params.id);
      const service = await this.serviceService.update(id, req.body, req.user!.id);
      res.json(service);
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message,
        },
      });
    }
  };

  delete = async (req: AuthRequest, res: Response) => {
    try {
      const id = parseInt(req.params.id);
      await this.serviceService.delete(id, req.user!.id);
      res.status(204).send();
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message,
        },
      });
    }
  };
}
