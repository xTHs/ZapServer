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

  private validateFileMagicBytes(buffer: Buffer, mimetype: string): boolean {
    if (buffer.length < 4) return false;

    const magicBytes = buffer.slice(0, 8);

    // JPEG: FF D8 FF
    if (mimetype === 'image/jpeg') {
      return magicBytes[0] === 0xff && magicBytes[1] === 0xd8 && magicBytes[2] === 0xff;
    }

    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (mimetype === 'image/png') {
      return (
        magicBytes[0] === 0x89 &&
        magicBytes[1] === 0x50 &&
        magicBytes[2] === 0x4e &&
        magicBytes[3] === 0x47
      );
    }

    // GIF: 47 49 46 38
    if (mimetype === 'image/gif') {
      return (
        magicBytes[0] === 0x47 &&
        magicBytes[1] === 0x49 &&
        magicBytes[2] === 0x46 &&
        magicBytes[3] === 0x38
      );
    }

    // WebP: 52 49 46 46 ... 57 45 42 50
    if (mimetype === 'image/webp') {
      return (
        magicBytes[0] === 0x52 &&
        magicBytes[1] === 0x49 &&
        magicBytes[2] === 0x46 &&
        magicBytes[3] === 0x46
      );
    }

    // PDF: 25 50 44 46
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
          // Validate file magic bytes
          if (!this.validateFileMagicBytes(file.buffer, file.mimetype)) {
            return res.status(400).json({
              error: {
                code: 'INVALID_FILE_TYPE',
                message: `File ${file.originalname} has invalid content type`,
              },
            });
          }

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

  getServiceFiles = async (req: AuthRequest, res: Response) => {
    try {
      const serviceId = parseInt(req.params.serviceId);
      const userId = req.user!.id;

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
