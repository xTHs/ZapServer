import { Router } from 'express';
import { ScheduleController } from '@/controllers/ScheduleController';
import { validate } from '@/middlewares/validation';
import { authenticate } from '@/middlewares/auth';
import { csrfProtection } from '@/middlewares/security';
import { createRateLimit } from '@/middlewares/rateLimit';
import { availabilitySchema, bookServiceSchema } from '@/validators/services';

// Rate limiting for scheduling operations
const scheduleRateLimit = createRateLimit(60 * 1000, 10, 'Too many scheduling requests');

const router = Router();
const scheduleController = new ScheduleController();

/**
 * @swagger
 * /schedule/availability:
 *   post:
 *     tags: [Schedule]
 *     summary: Verificar disponibilidade
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [servico_id, data, janela]
 *             properties:
 *               servico_id:
 *                 type: integer
 *               data:
 *                 type: string
 *                 format: date
 *               janela:
 *                 type: object
 *                 properties:
 *                   inicio:
 *                     type: string
 *                   fim:
 *                     type: string
 *     responses:
 *       200:
 *         description: Slots disponíveis
 */
router.post(
  '/availability',
  scheduleRateLimit,
  validate(availabilitySchema),
  scheduleController.getAvailability
);

/**
 * @swagger
 * /schedule/book:
 *   post:
 *     tags: [Schedule]
 *     summary: Agendar serviço
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [servico_id, horario_previsto]
 *             properties:
 *               servico_id:
 *                 type: integer
 *               prestador_id:
 *                 type: integer
 *               horario_previsto:
 *                 type: string
 *                 format: date-time
 *     responses:
 *       200:
 *         description: Serviço agendado
 */
router.post(
  '/book',
  authenticate,
  csrfProtection,
  scheduleRateLimit,
  validate(bookServiceSchema),
  scheduleController.bookService
);

export default router;
