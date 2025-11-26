import { Router } from 'express';
import { ServiceController } from '@/controllers/ServiceController';
import { validate } from '@/middlewares/validation';
import { authenticate, authorize, checkOwnership } from '@/middlewares/auth';
import { csrfProtection } from '@/middlewares/security';
import { searchServicesSchema, createServiceSchema } from '@/validators/services';

const router = Router();
const serviceController = new ServiceController();

router.get('/search', authenticate, validate(searchServicesSchema), serviceController.search);

router.get('/:id', authenticate, serviceController.getById);

router.post(
  '/',
  authenticate,
  authorize(['cliente', 'prestador']),
  validate(createServiceSchema),
  serviceController.create
);

router.put('/:id', authenticate, checkOwnership('service'), serviceController.update);

router.delete('/:id', authenticate, checkOwnership('service'), serviceController.delete);

export default router;
