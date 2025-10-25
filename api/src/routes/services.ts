import { Router } from 'express';
import { ServiceController } from '@/controllers/ServiceController';
import { validate } from '@/middlewares/validation';
import { authenticate, authorize } from '@/middlewares/auth';
import { csrfProtection } from '@/middlewares/security';
import { searchServicesSchema, createServiceSchema } from '@/validators/services';

const router = Router();
const serviceController = new ServiceController();

router.get('/search', validate(searchServicesSchema), serviceController.search);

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

router.put('/:id', authenticate, csrfProtection, serviceController.update);

router.delete('/:id', authenticate, csrfProtection, serviceController.delete);

export default router;
