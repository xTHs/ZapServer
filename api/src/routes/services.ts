import { Router } from 'express';
import { ServiceController } from '@/controllers/ServiceController';
import { validate } from '@/middlewares/validation';
import { authenticate, authorize } from '@/middlewares/auth';
import { csrfProtection } from '@/middlewares/security';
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
  csrfProtection,
  validate(createServiceSchema),
  serviceController.create
);

// Update service
/**
 * @swagger
 * /services/{id}:
 *   put:
 *     tags: [Services]
 *     summary: Atualizar serviço
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *     responses:
 *       200:
 *         description: Serviço atualizado
 */
router.put('/:id', authenticate, csrfProtection, serviceController.update);

/**
 * @swagger
 * /services/{id}:
 *   delete:
 *     tags: [Services]
 *     summary: Deletar serviço
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: integer
 *     responses:
 *       204:
 *         description: Serviço deletado
 */
router.delete('/:id', authenticate, csrfProtection, serviceController.delete);

export default router;
