import { Request, Response } from 'express';
import { redisClient } from '@/config/redis';

export class PublicController {
  getLanding = async (req: Request, res: Response) => {
    const cacheKey = 'landing:v1';
    
    try {
      const cached = await redisClient.get(cacheKey);
      if (cached) {
        return res.json(JSON.parse(cached));
      }

      const landingData = {
        title: 'ZapServer - Conectando Você aos Melhores Serviços',
        subtitle: 'Encontre profissionais qualificados para suas necessidades',
        benefits: [
          'Profissionais verificados',
          'Pagamento seguro',
          'Suporte 24/7',
          'Avaliações reais'
        ],
        differentials: [
          'Geolocalização inteligente',
          'Chat em tempo real',
          'Sistema de avaliações',
          'Múltiplas formas de pagamento'
        ],
        heroImages: [
          '/images/hero1.jpg',
          '/images/hero2.jpg',
          '/images/hero3.jpg'
        ]
      };

      await redisClient.setEx(cacheKey, 5 * 60, JSON.stringify(landingData));
      res.json(landingData);
    } catch (error) {
      res.status(500).json({
        error: {
          code: 'INTERNAL',
          message: 'Erro interno do servidor'
        }
      });
    }
  };

  getMenu = async (req: Request, res: Response) => {
    const menuData = {
      items: [
        { label: 'Início', path: '/', icon: 'home' },
        { label: 'Serviços', path: '/services', icon: 'services' },
        { label: 'Como Funciona', path: '/how-it-works', icon: 'info' },
        { label: 'Contato', path: '/contact', icon: 'contact' }
      ]
    };
    res.json(menuData);
  };

  getLinks = async (req: Request, res: Response) => {
    const linksData = {
      social: [
        { name: 'Facebook', url: 'https://facebook.com/zapserver' },
        { name: 'Instagram', url: 'https://instagram.com/zapserver' },
        { name: 'Twitter', url: 'https://twitter.com/zapserver' }
      ],
      legal: [
        { name: 'Termos de Uso', url: '/terms' },
        { name: 'Política de Privacidade', url: '/privacy' },
        { name: 'FAQ', url: '/faq' }
      ]
    };
    res.json(linksData);
  };

  getBreadcrumbs = async (req: Request, res: Response) => {
    const path = req.query.path as string || '/';
    const segments = path.split('/').filter(Boolean);
    
    const breadcrumbs = [{ label: 'Início', path: '/' }];
    
    let currentPath = '';
    segments.forEach(segment => {
      currentPath += `/${segment}`;
      breadcrumbs.push({
        label: segment.charAt(0).toUpperCase() + segment.slice(1),
        path: currentPath
      });
    });

    res.json({ breadcrumbs });
  };
}