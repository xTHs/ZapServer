import { Router } from 'express';
import { UploadController } from '@/controllers/UploadController';
import { authenticate } from '@/middlewares/auth';
import { createRateLimit } from '@/middlewares/rateLimit';
import { csrfProtection } from '@/middlewares/security';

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
  csrfProtection,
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

/**
 * @swagger
 * /uploads/{fileId}:
 *   delete:
 *     tags: [Uploads]
 *     summary: Deletar arquivo
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: fileId
 *         required: true
 *         schema:
 *           type: string
 *     responses:
 *       204:
 *         description: Arquivo deletado
 *       404:
 *         description: Arquivo não encontrado
 */
router.delete('/:fileId', authenticate, csrfProtection, uploadController.deleteFile);

export default router;
