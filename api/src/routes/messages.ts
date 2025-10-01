import { Router } from 'express';
import { MessageController } from '@/controllers/MessageController';
import { authenticate } from '@/middlewares/auth';

const router = Router();
const messageController = new MessageController();

/**
 * @swagger
 * /services/{serviceId}/messages:
 *   get:
 *     tags: [Messages]
 *     summary: Obter mensagens do serviço
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: serviceId
 *         required: true
 *         schema:
 *           type: integer
 *       - in: query
 *         name: cursor
 *         schema:
 *           type: string
 *       - in: query
 *         name: limit
 *         schema:
 *           type: integer
 *           default: 20
 *     responses:
 *       200:
 *         description: Lista de mensagens
 */
router.get('/:serviceId/messages', authenticate, messageController.getMessages);

export default router;
