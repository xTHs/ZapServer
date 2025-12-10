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

router.put('/:id', authenticate, checkClientOwnership, serviceController.update);

// DEPRECATED: Old accept flow - use /ofertas instead
router.post('/:id/accept', authenticate, (req, res) => {
  res.status(410).json({
    error: {
      code: 'DEPRECATED_ENDPOINT',
      message: 'Use POST /ofertas to create offers instead of direct acceptance'
    }
  });
});

router.put('/:id/status', authenticate, serviceController.updateStatus);

router.delete('/:id', authenticate, checkClientOwnership, serviceController.delete);

export default router;
