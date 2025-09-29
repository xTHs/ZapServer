import { Router } from 'express';
import { PublicController } from '@/controllers/PublicController';
import { ServiceController } from '@/controllers/ServiceController';

const router = Router();
const publicController = new PublicController();
const serviceController = new ServiceController();

/**
 * @swagger
 * /public/landing:
 *   get:
 *     tags: [Public]
 *     summary: Obter dados da landing page
 *     responses:
 *       200:
 *         description: Dados da landing page
 */
router.get('/landing', publicController.getLanding);

/**
 * @swagger
 * /public/services/carousel:
 *   get:
 *     tags: [Public]
 *     summary: Obter serviços em destaque
 *     responses:
 *       200:
 *         description: Lista de serviços em destaque
 */
router.get('/services/carousel', serviceController.getCarousel);

router.get('/menu', publicController.getMenu);
router.get('/links', publicController.getLinks);
router.get('/breadcrumbs', publicController.getBreadcrumbs);

export default router;
