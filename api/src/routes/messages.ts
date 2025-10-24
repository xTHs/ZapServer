import { Router } from 'express';
import { MessageController } from '@/controllers/MessageController';
import { authenticate } from '@/middlewares/auth';
import { validate } from '@/middlewares/validation';
import { getMessagesSchema } from '@/validators/messages';

const router = Router();
const messageController = new MessageController();

/**
 * @swagger
 * /messages/{serviceId}:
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
 *         description: ID do serviço
 *       - in: query
 *         name: cursor
 *         schema:
 *           type: string
 *           format: date-time
 *         description: Cursor para paginação
 *       - in: query
 *         name: limit
 *         schema:
 *           type: integer
 *           minimum: 1
 *           maximum: 100
 *           default: 20
 *         description: Número de mensagens por página
 *     responses:
 *       200:
 *         description: Lista de mensagens com cursor de paginação
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 data:
 *                   type: array
 *                   items:
 *                     type: object
 *                 nextCursor:
 *                   type: string
 *                   format: date-time
 *                 hasMore:
 *                   type: boolean
 *       400:
 *         description: Parâmetros inválidos
 *       404:
 *         description: Serviço não encontrado
 */
router.get(
  '/:serviceId',
  authenticate,
  validate(getMessagesSchema),
  messageController.getMessages
);

export default router;
