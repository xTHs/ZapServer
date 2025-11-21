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

router.post(
  '/availability',
  authenticate,
  csrfProtection,
  scheduleRateLimit,
  validate(availabilitySchema),
  scheduleController.getAvailability
);

router.post(
  '/book',
  authenticate,
  csrfProtection,
  scheduleRateLimit,
  validate(bookServiceSchema),
  scheduleController.bookService
);

export default router;
