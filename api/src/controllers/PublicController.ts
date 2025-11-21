import { Request, Response } from 'express';
import { AppDataSource } from '@/config/database';
import { Categoria } from '@/models/entities/Categoria';
import { redisClient } from '@/config/redis';
import { logger } from '@/utils/logger';

// Safe JSON parsing to prevent deserialization attacks
const safeJsonParse = (jsonString: string): any => {
  try {
    return JSON.parse(jsonString, (key, value) => {
      // Prevent prototype pollution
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
  getLanding = async (req: Request, res: Response) => {
    const cacheKey = 'landing:v1';

    try {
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
        benefits: [
          'Profissionais verificados',
          'Pagamento seguro',
          'Suporte 24/7',
          'Avaliações reais',
        ],
        differentials: [
          'Geolocalização inteligente',
          'Chat em tempo real',
          'Sistema de avaliações',
          'Múltiplas formas de pagamento',
        ],
        heroImages: ['/images/hero1.jpg', '/images/hero2.jpg', '/images/hero3.jpg'],
      };

      // Cache with error handling to prevent resource leaks
      try {
        await redisClient.setEx(cacheKey, 5 * 60, JSON.stringify(landingData));
      } catch (cacheError: any) {
        logger.warn('Failed to cache landing data', { error: cacheError.message });
      }

      res.json(landingData);
    } catch (error: any) {
      logger.error('Landing page error', { error: error.message });
      res.status(500).json({
        error: {
          code: 'INTERNAL_ERROR',
          message: 'Erro interno do servidor',
        },
      });
    }
  };

  getMenu = async (req: Request, res: Response) => {
    try {
      const menuData = {
        items: [
          { label: 'Início', path: '/', icon: 'home' },
          { label: 'Serviços', path: '/services', icon: 'services' },
          { label: 'Como Funciona', path: '/how-it-works', icon: 'info' },
          { label: 'Contato', path: '/contact', icon: 'contact' },
        ],
      };
      res.json(menuData);
    } catch (error: any) {
      logger.error('Menu data error', { error: error.message });
      res.status(500).json({
        error: {
          code: 'INTERNAL_ERROR',
          message: 'Erro interno do servidor',
        },
      });
    }
  };

  getLinks = async (req: Request, res: Response) => {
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
      res.json(linksData);
    } catch (error: any) {
      logger.error('Links data error', { error: error.message });
      res.status(500).json({
        error: {
          code: 'INTERNAL_ERROR',
          message: 'Erro interno do servidor',
        },
      });
    }
  };

  getBreadcrumbs = async (req: Request, res: Response) => {
    try {
      const path = (req.query.path as string) || '/';

      // Validate and sanitize path to prevent path traversal
      if (typeof path !== 'string' || path.length > 200 || path.includes('..')) {
        return res.status(400).json({
          error: {
            code: 'INVALID_PATH',
            message: 'Invalid path parameter',
          },
        });
      }

      const segments = path.split('/').filter(Boolean).slice(0, 10); // Limit segments
      const breadcrumbs = [{ label: 'Início', path: '/' }];

      let currentPath = '';
      segments.forEach((segment) => {
        // Sanitize segment
        const cleanSegment = segment.replace(/[^a-zA-Z0-9-_]/g, '').substring(0, 50);
        if (cleanSegment) {
          currentPath += `/${cleanSegment}`;
          breadcrumbs.push({
            label: cleanSegment.charAt(0).toUpperCase() + cleanSegment.slice(1),
            path: currentPath,
          });
        }
      });

      res.json({ breadcrumbs });
    } catch (error: any) {
      logger.error('Breadcrumbs error', { error: error.message });
      res.status(500).json({
        error: {
          code: 'INTERNAL_ERROR',
          message: 'Erro interno do servidor',
        },
      });
    }
  };

  getCategories = async (req: Request, res: Response) => {
    const cacheKey = 'categories:all';

    try {
      // Tentar buscar do cache
      const cached = await redisClient.get(cacheKey);
      if (cached) {
        const parsedData = safeJsonParse(cached);
        if (parsedData) {
          return res.json(parsedData);
        }
      }

      // Buscar do banco de dados
      const categories = await this.categoriaRepository.find({
        where: { ativo: true },
        order: { nome: 'ASC' },
      });

      const response = {
        data: categories,
        meta: {
          total: categories.length,
          timestamp: new Date().toISOString(),
        },
      };

      // Cachear por 10 minutos
      try {
        await redisClient.setEx(cacheKey, 10 * 60, JSON.stringify(response));
      } catch (cacheError: any) {
        logger.warn('Failed to cache categories', { error: cacheError.message });
      }

      res.json(response);
    } catch (error: any) {
      logger.error('Failed to get categories', { error: error.message });
      res.status(500).json({
        error: {
          code: 'CATEGORIES_ERROR',
          message: 'Failed to load categories',
        },
      });
    }
  };
}
