import { Request, Response, NextFunction } from 'express';
import { AppDataSource } from '@/config/database';
import { Categoria } from '@/models/entities/Categoria';
import { redisClient } from '@/config/redis';
import { logger } from '@/utils/logger';
import { successResponse } from '@/utils/response';
import { ValidationError } from '@/shared/errors';

const safeJsonParse = (jsonString: string): any => {
  try {
    return JSON.parse(jsonString, (key, value) => {
      if (key === '__proto__' || key === 'constructor' || key === 'prototype') {
        return undefined;
      }
      return value;
    });
  } catch (error) {
    return null;
  }
};

export class PublicController {
  private categoriaRepository = AppDataSource.getRepository(Categoria);

  getLanding = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const cacheKey = 'landing:v1';
      const cached = await redisClient.get(cacheKey);
      
      if (cached) {
        const parsedData = safeJsonParse(cached);
        if (parsedData) {
          return res.json(parsedData);
        }
      }

      const landingData = {
        title: 'ZapServer - Conectando Você aos Melhores Serviços',
        subtitle: 'Encontre profissionais qualificados para suas necessidades',
        benefits: ['Profissionais verificados', 'Pagamento seguro', 'Suporte 24/7', 'Avaliações reais'],
        differentials: ['Geolocalização inteligente', 'Chat em tempo real', 'Sistema de avaliações', 'Múltiplas formas de pagamento'],
        heroImages: ['/images/hero1.jpg', '/images/hero2.jpg', '/images/hero3.jpg'],
      };

      try {
        await redisClient.setEx(cacheKey, 5 * 60, JSON.stringify(landingData));
      } catch (cacheError: any) {
        logger.warn('Failed to cache landing data', { error: cacheError.message });
      }

      res.json(successResponse(landingData));
    } catch (error) {
      next(error);
    }
  };

  getMenu = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const menuData = {
        items: [
          { label: 'Início', path: '/', icon: 'home' },
          { label: 'Serviços', path: '/services', icon: 'services' },
          { label: 'Como Funciona', path: '/how-it-works', icon: 'info' },
          { label: 'Contato', path: '/contact', icon: 'contact' },
        ],
      };
      res.json(successResponse(menuData));
    } catch (error) {
      next(error);
    }
  };

  getLinks = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const linksData = {
        social: [
          { name: 'Facebook', url: 'https://facebook.com/zapserver' },
          { name: 'Instagram', url: 'https://instagram.com/zapserver' },
          { name: 'Twitter', url: 'https://twitter.com/zapserver' },
        ],
        legal: [
          { name: 'Termos de Uso', url: '/terms' },
          { name: 'Política de Privacidade', url: '/privacy' },
          { name: 'FAQ', url: '/faq' },
        ],
      };
      res.json(successResponse(linksData));
    } catch (error) {
      next(error);
    }
  };

  getBreadcrumbs = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const path = (req.query.path as string) || '/';

      if (typeof path !== 'string' || path.length > 200 || path.includes('..')) {
        throw new ValidationError('Invalid path parameter');
      }

      const segments = path.split('/').filter(Boolean).slice(0, 10);
      const breadcrumbs = [{ label: 'Início', path: '/' }];

      let currentPath = '';
      segments.forEach((segment) => {
        const cleanSegment = segment.replace(/[^a-zA-Z0-9-_]/g, '').substring(0, 50);
        if (cleanSegment) {
          currentPath += `/${cleanSegment}`;
          breadcrumbs.push({
            label: cleanSegment.charAt(0).toUpperCase() + cleanSegment.slice(1),
            path: currentPath,
          });
        }
      });

      res.json(successResponse({ breadcrumbs }));
    } catch (error) {
      next(error);
    }
  };

  getCategories = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const cacheKey = 'categories:all';
      const cached = await redisClient.get(cacheKey);
      
      if (cached) {
        const parsedData = safeJsonParse(cached);
        if (parsedData) {
          return res.json(parsedData);
        }
      }

      const categories = await this.categoriaRepository.find({
        where: { ativo: true },
        order: { nome: 'ASC' },
      });

      const response = successResponse(categories);

      try {
        await redisClient.setEx(cacheKey, 10 * 60, JSON.stringify(response));
      } catch (cacheError: any) {
        logger.warn('Failed to cache categories', { error: cacheError.message });
      }

      res.json(response);
    } catch (error) {
      next(error);
    }
  };
}
