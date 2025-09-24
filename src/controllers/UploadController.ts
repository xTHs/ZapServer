import { Request, Response } from 'express';
import multer from 'multer';
import { UploadService } from '@/services/UploadService';
import { AuthRequest } from '@/middlewares/auth';

// Memory storage for security validation before saving
const upload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 5 * 1024 * 1024, // 5MB
    files: 5 // Max 5 files per request
  },
  fileFilter: (req, file, cb) => {
    // Basic filter (real validation happens in service)
    const allowedMimes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp', 'application/pdf'];
    
    if (allowedMimes.includes(file.mimetype)) {
      cb(null, true);
    } else {
      cb(new Error('File type not allowed'));
    }
  }
});

export class UploadController {
  private uploadService = new UploadService();

  uploadMiddleware = upload.array('files', 5);

  uploadFiles = async (req: AuthRequest, res: Response) => {
    try {
      const files = req.files as Express.Multer.File[];
      const serviceId = parseInt(req.body.service_id);

      if (!files || files.length === 0) {
        return res.status(400).json({
          error: {
            code: 'VALIDATION_ERROR',
            message: 'No files provided'
          }
        });
      }

      const uploadPromises = files.map(file => 
        this.uploadService.uploadFile(
          file.buffer,
          file.originalname,
          serviceId,
          req.user!.id
        )
      );

      const results = await Promise.all(uploadPromises);

      res.status(201).json({
        message: 'Files uploaded successfully',
        files: results
      });

    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'UPLOAD_ERROR',
          message: error.message
        }
      });
    }
  };

  getServiceFiles = async (req: Request, res: Response) => {
    try {
      const serviceId = parseInt(req.params.serviceId);
      const files = await this.uploadService.getServiceFiles(serviceId);
      res.json(files);
    } catch (error: any) {
      res.status(400).json({
        error: {
          code: 'VALIDATION_ERROR',
          message: error.message
        }
      });
    }
  };

  deleteFile = async (req: AuthRequest, res: Response) => {
    try {
      const fileId = req.params.fileId;
      await this.uploadService.deleteFile(fileId, req.user!.id);
      res.status(204).send();
    } catch (error: any) {
      res.status(404).json({
        error: {
          code: 'RESOURCE_NOT_FOUND',
          message: error.message
        }
      });
    }
  };
}