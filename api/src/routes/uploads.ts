import { Router } from 'express';
import { UploadController } from '@/controllers/UploadController';
import { authenticate } from '@/middlewares/auth';
import { createRateLimit } from '@/middlewares/rateLimit';
import { csrfProtection } from '@/middlewares/security';

const router = Router();
const uploadController = new UploadController();

// Stricter rate limit for uploads
const uploadRateLimit = createRateLimit(15 * 60 * 1000, 20, 'Too many upload attempts');

router.post(
  '/',
  authenticate,
  csrfProtection,
  uploadRateLimit,
  uploadController.uploadMiddleware,
  uploadController.uploadFiles
);

router.get('/service/:serviceId', authenticate, uploadController.getServiceFiles);

router.delete('/:fileId', authenticate, csrfProtection, uploadController.deleteFile);

export default router;
