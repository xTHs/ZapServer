import { Response, NextFunction } from 'express';
import multer from 'multer';
import { UploadService } from '@/services/UploadService';
import { AuthRequest } from '@/middlewares/auth';
import { ValidationError } from '@/shared/errors';
import { successResponse } from '@/utils/response';

const upload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 5 * 1024 * 1024,
    files: 5,
    fieldSize: 1024 * 1024,
  },
  fileFilter: (req, file, cb) => {
    try {
      const allowedMimes = [
        'image/jpeg',
        'image/png',
        'image/gif',
        'image/webp',
        'application/pdf',
      ];
      if (!allowedMimes.includes(file.mimetype)) {
        return cb(new Error('File type not allowed'));
      }

      const filename = file.originalname;
      if (!filename || filename.includes('..') || filename.includes('/') || filename.includes('\\')) {
        return cb(new Error('Invalid filename'));
      }

      const allowedExts = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.pdf'];
      const ext = filename.toLowerCase().substring(filename.lastIndexOf('.'));
      if (!allowedExts.includes(ext)) {
        return cb(new Error('File extension not allowed'));
      }

      cb(null, true);
    } catch (error) {
      cb(new Error('File validation failed'));
    }
  },
});

export class UploadController {
  private uploadService = new UploadService();

  uploadMiddleware = upload.array('files', 5);

  private validateFileMagicBytes(buffer: Buffer, mimetype: string): boolean {
    if (buffer.length < 4) return false;

    const magicBytes = buffer.slice(0, 8);

    if (mimetype === 'image/jpeg') {
      return magicBytes[0] === 0xff && magicBytes[1] === 0xd8 && magicBytes[2] === 0xff;
    }

    if (mimetype === 'image/png') {
      return (
        magicBytes[0] === 0x89 &&
        magicBytes[1] === 0x50 &&
        magicBytes[2] === 0x4e &&
        magicBytes[3] === 0x47
      );
    }

    if (mimetype === 'image/gif') {
      return (
        magicBytes[0] === 0x47 &&
        magicBytes[1] === 0x49 &&
        magicBytes[2] === 0x46 &&
        magicBytes[3] === 0x38
      );
    }

    if (mimetype === 'image/webp') {
      return (
        magicBytes[0] === 0x52 &&
        magicBytes[1] === 0x49 &&
        magicBytes[2] === 0x46 &&
        magicBytes[3] === 0x46
      );
    }

    if (mimetype === 'application/pdf') {
      return (
        magicBytes[0] === 0x25 &&
        magicBytes[1] === 0x50 &&
        magicBytes[2] === 0x44 &&
        magicBytes[3] === 0x46
      );
    }

    return false;
  }

  uploadFiles = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const files = req.files as any[];
      const serviceId = parseInt(req.body.service_id);

      if (!files || files.length === 0) {
        throw new ValidationError('No files provided');
      }

      if (!serviceId || isNaN(serviceId)) {
        throw new ValidationError('Valid service ID required');
      }

      const results = [];
      for (const file of files) {
        if (!this.validateFileMagicBytes(file.buffer, file.mimetype)) {
          throw new ValidationError(`File ${file.originalname} has invalid content type`);
        }

        const result = await this.uploadService.uploadFile(
          file.buffer,
          file.originalname,
          serviceId,
          req.user!.id
        );
        results.push(result);
      }

      res.status(201).json(successResponse({ files: results }));
    } catch (error) {
      next(error);
    }
  };

  getServiceFiles = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const serviceId = parseInt(req.params.serviceId);

      if (!serviceId || isNaN(serviceId)) {
        throw new ValidationError('Valid service ID required');
      }

      const files = await this.uploadService.getServiceFiles(serviceId);
      res.json(successResponse({ files }));
    } catch (error) {
      next(error);
    }
  };

  deleteFile = async (req: AuthRequest, res: Response, next: NextFunction) => {
    try {
      const fileId = req.params.fileId;

      if (!fileId || typeof fileId !== 'string') {
        throw new ValidationError('Valid file ID required');
      }

      await this.uploadService.deleteFile(fileId, req.user!.id);
      res.status(204).send();
    } catch (error) {
      next(error);
    }
  };
}
