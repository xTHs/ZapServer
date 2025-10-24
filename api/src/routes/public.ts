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

/**
 * @swagger
 * /public/menu:
 *   get:
 *     tags: [Public]
 *     summary: Obter menu de navegação
 *     responses:
 *       200:
 *         description: Itens do menu principal
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 items:
 *                   type: array
 *                   items:
 *                     type: object
 *                     properties:
 *                       label:
 *                         type: string
 *                       path:
 *                         type: string
 *                       icon:
 *                         type: string
 */
router.get('/menu', publicController.getMenu);

/**
 * @swagger
 * /public/links:
 *   get:
 *     tags: [Public]
 *     summary: Obter links úteis
 *     responses:
 *       200:
 *         description: Links sociais e legais
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 social:
 *                   type: array
 *                   items:
 *                     type: object
 *                 legal:
 *                   type: array
 *                   items:
 *                     type: object
 */
router.get('/links', publicController.getLinks);

/**
 * @swagger
 * /public/breadcrumbs:
 *   get:
 *     tags: [Public]
 *     summary: Gerar breadcrumbs para navegação
 *     parameters:
 *       - in: query
 *         name: path
 *         schema:
 *           type: string
 *         description: Caminho atual para gerar breadcrumbs
 *     responses:
 *       200:
 *         description: Breadcrumbs gerados
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 breadcrumbs:
 *                   type: array
 *                   items:
 *                     type: object
 *                     properties:
 *                       label:
 *                         type: string
 *                       path:
 *                         type: string
 *       400:
 *         description: Parâmetro de caminho inválido
 */
router.get('/breadcrumbs', publicController.getBreadcrumbs);

export default router;
