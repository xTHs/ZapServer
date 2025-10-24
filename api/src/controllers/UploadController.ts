import { Request, Response } from 'express';
import multer from 'multer';
import { UploadService } from '@/services/UploadService';
import { AuthRequest } from '@/middlewares/auth';

// Secure memory storage with comprehensive validation
const upload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 5 * 1024 * 1024, // 5MB
    files: 5, // Max 5 files per request
    fieldSize: 1024 * 1024, // 1MB field size
  },
  fileFilter: (req, file, cb) => {
    try {
      // Validate MIME type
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

      // Validate filename for path traversal
      const filename = file.originalname;
      if (
        !filename ||
        filename.includes('..') ||
        filename.includes('/') ||
        filename.includes('\\')
      ) {
        return cb(new Error('Invalid filename'));
      }

      // Validate file extension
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

  uploadFiles = async (req: AuthRequest, res: Response) => {
    try {
      const files = req.files as any[];
      const serviceId = parseInt(req.body.service_id);

      // Validate inputs
      if (!files || files.length === 0) {
        return res.status(400).json({
          error: {
            code: 'VALIDATION_ERROR',
            message: 'No files provided',
          },
        });
      }

      if (!serviceId || isNaN(serviceId)) {
        return res.status(400).json({
          error: {
            code: 'VALIDATION_ERROR',
            message: 'Valid service ID required',
          },
        });
      }

      // Process files sequentially to avoid memory issues
      const results = [];
      for (const file of files) {
        try {
          const result = await this.uploadService.uploadFile(
            file.buffer,
            file.originalname,
            serviceId,
            req.user!.id
          );
          results.push(result);
        } catch (fileError: any) {
          return res.status(400).json({
            error: {
              code: 'FILE_UPLOAD_ERROR',
              message: `Failed to upload ${file.originalname}: ${fileError.message}`,
            },
          });
        }
      }

      res.status(201).json({
        message: 'Files uploaded successfully',
        files: results,
      });
    } catch (error: any) {
      res.status(500).json({
        error: {
          code: 'UPLOAD_ERROR',
          message: 'Upload failed',
        },
      });
    }
  };

  getServiceFiles = async (req: Request, res: Response) => {
    try {
      const serviceId = parseInt(req.params.serviceId);

      if (!serviceId || isNaN(serviceId)) {
        return res.status(400).json({
          error: {
            code: 'VALIDATION_ERROR',
            message: 'Valid service ID required',
          },
        });
      }

      const files = await this.uploadService.getServiceFiles(serviceId);
      res.json(files);
    } catch (error: any) {
      res.status(500).json({
        error: {
          code: 'SERVICE_ERROR',
          message: 'Failed to retrieve files',
        },
      });
    }
  };

  deleteFile = async (req: AuthRequest, res: Response) => {
    try {
      const fileId = req.params.fileId;

      if (!fileId || typeof fileId !== 'string') {
        return res.status(400).json({
          error: {
            code: 'VALIDATION_ERROR',
            message: 'Valid file ID required',
          },
        });
      }

      await this.uploadService.deleteFile(fileId, req.user!.id);
      res.status(204).send();
    } catch (error: any) {
      const statusCode = error.message.includes('not found') ? 404 : 500;
      res.status(statusCode).json({
        error: {
          code: statusCode === 404 ? 'RESOURCE_NOT_FOUND' : 'DELETE_ERROR',
          message: statusCode === 404 ? 'File not found' : 'Failed to delete file',
        },
      });
    }
  };
}
