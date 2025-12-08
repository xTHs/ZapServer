import { Router } from 'express';
import { ServiceController } from '@/controllers/ServiceController';
import { validate } from '@/middlewares/validation';
import { authenticate, authorize, checkOwnership } from '@/middlewares/auth';
import { searchServicesSchema, createServiceSchema } from '@/validators/services';
import { idParamSchema, updateServiceSchema } from '@/validators/common';

const router = Router();
const serviceController = new ServiceController();

// Provider-specific routes (must be before /:id to avoid conflicts)
router.get('/provider/orders', authenticate, authorize(['prestador']), serviceController.getProviderOrders);

router.get('/provider/available', authenticate, authorize(['prestador']), serviceController.getAvailableOrders);

router.get('/provider/recommended', authenticate, authorize(['prestador']), serviceController.getRecommendedOrders);

router.get('/search', authenticate, validate(searchServicesSchema), serviceController.search);

router.get('/:id', authenticate, validate(idParamSchema, 'params'), serviceController.getById);

router.post(
  '/',
  authenticate,
  authorize(['cliente', 'prestador']),
  validate(createServiceSchema),
  serviceController.create
);

router.put('/:id', authenticate, validate(idParamSchema, 'params'), validate(updateServiceSchema), checkOwnership('service'), serviceController.update);

router.delete('/:id', authenticate, validate(idParamSchema, 'params'), checkOwnership('service'), serviceController.delete);

router.patch('/:id/complete', authenticate, validate(idParamSchema, 'params'), serviceController.complete);

router.patch('/:id/cancel', authenticate, validate(idParamSchema, 'params'), serviceController.cancel);

export default router;
