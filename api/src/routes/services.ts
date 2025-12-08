import { Router } from 'express';
import { ServiceController } from '@/controllers/ServiceController';
import { validate } from '@/middlewares/validation';
import { authenticate, authorize, checkOwnership } from '@/middlewares/auth';
import { checkClientOwnership } from '@/middlewares/ownership';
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

router.put('/:id/status', authenticate, serviceController.updateStatus);

router.put('/:id', authenticate, checkClientOwnership, serviceController.update);

// Prestadores podem atualizar status do serviço
router.put('/:id/status', authenticate, serviceController.updateStatus);

router.delete('/:id', authenticate, checkClientOwnership, serviceController.delete);

export default router;
