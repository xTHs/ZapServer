import { Router } from 'express';
import { ServiceController } from '@/controllers/ServiceController';
import { validate } from '@/middlewares/validation';
import { authenticate, authorize } from '@/middlewares/auth';
import { searchServicesSchema, createServiceSchema } from '@/validators/services';

const router = Router();
const serviceController = new ServiceController();

/**
 * @swagger
 * /services/search:
 *   get:
 *     tags: [Services]
 *     summary: Buscar serviços
 *     parameters:
 *       - in: query
 *         name: q
 *         schema:
 *           type: string
 *       - in: query
 *         name: categoria_id
 *         schema:
 *           type: integer
 *       - in: query
 *         name: lat
 *         schema:
 *           type: number
 *       - in: query
 *         name: lon
 *         schema:
 *           type: number
 *       - in: query
 *         name: raio_km
 *         schema:
 *           type: number
 *       - in: query
 *         name: page
 *         schema:
 *           type: integer
 *           default: 1
 *       - in: query
 *         name: pageSize
 *         schema:
 *           type: integer
 *           default: 20
 *     responses:
 *       200:
 *         description: Lista de serviços
 */
router.get('/search', validate(searchServicesSchema), serviceController.search);

/**
 * @swagger
 * /services/{id}:
 *   get:
 *     tags: [Services]
 *     summary: Obter serviço por ID
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *     responses:
 *       200:
 *         description: Detalhes do serviço
 *       404:
 *         description: Serviço não encontrado
 */
router.get('/:id', serviceController.getById);

router.post(
  '/',
  authenticate,
  authorize(['cliente']),
  validate(createServiceSchema),
  serviceController.create
);

// Update service
router.put('/:id', authenticate, serviceController.update);

// Delete service
router.delete('/:id', authenticate, serviceController.delete);

export default router;
