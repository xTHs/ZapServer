import { Router } from 'express';
import { UploadController } from '@/controllers/UploadController';
import { authenticate } from '@/middlewares/auth';
import { createRateLimit } from '@/middlewares/rateLimit';

const router = Router();
const uploadController = new UploadController();

// Stricter rate limit for uploads
const uploadRateLimit = createRateLimit(15 * 60 * 1000, 20, 'Too many upload attempts');

/**
 * @swagger
 * /uploads:
 *   post:
 *     tags: [Uploads]
 *     summary: Upload arquivos para serviço
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         multipart/form-data:
 *           schema:
 *             type: object
 *             properties:
 *               files:
 *                 type: array
 *                 items:
 *                   type: string
 *                   format: binary
 *               service_id:
 *                 type: integer
 *     responses:
 *       201:
 *         description: Arquivos enviados com sucesso
 *       400:
 *         description: Arquivo rejeitado por segurança
 */
router.post(
  '/',
  authenticate,
  uploadRateLimit,
  uploadController.uploadMiddleware,
  uploadController.uploadFiles
);

/**
 * @swagger
 * /uploads/service/{serviceId}:
 *   get:
 *     tags: [Uploads]
 *     summary: Listar arquivos do serviço
 *     parameters:
 *       - in: path
 *         name: serviceId
 *         required: true
 *         schema:
 *           type: integer
 *     responses:
 *       200:
 *         description: Lista de arquivos
 */
router.get('/service/:serviceId', uploadController.getServiceFiles);

router.delete('/:fileId', authenticate, uploadController.deleteFile);

export default router;
