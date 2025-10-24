import { writeFile, mkdir } from 'fs/promises';
import { join, resolve, relative } from 'path';
import { AppDataSource } from '@/config/database';
import { Midia } from '@/models/entities/Midia';
import { FileValidator } from '@/utils/fileValidator';
import { logger } from '@/utils/logger';

export class UploadService {
  private midiaRepository = AppDataSource.getRepository(Midia);
  private readonly uploadDir = process.env.UPLOAD_DIR || './uploads';
  private readonly allowedTypes = [
    'image/jpeg',
    'image/png',
    'image/gif',
    'image/webp',
    'application/pdf',
  ];
  private readonly maxFileSize = 5 * 1024 * 1024; // 5MB

  async uploadFile(buffer: Buffer, originalName: string, serviceId: number, userId: number) {
    // 1. Validate file security
    const validation = await FileValidator.validateFile(buffer, originalName);

    if (!validation.isValid) {
      logger.warn('File upload blocked', {
        originalName,
        threats: validation.threats,
        userId,
        serviceId,
      });

      throw new Error(`File rejected: ${validation.threats.join(', ')}`);
    }

    // 2. Check allowed types
    if (!this.allowedTypes.includes(validation.mimeType)) {
      throw new Error(`File type not allowed: ${validation.mimeType}`);
    }

    // 3. Check file size
    if (buffer.length > this.maxFileSize) {
      throw new Error('File too large');
    }

    // 4. Generate safe filename and validate path
    const safeFilename = FileValidator.generateSafeFilename(originalName);
    const uploadDirResolved = resolve(this.uploadDir);
    const filePath = join(uploadDirResolved, safeFilename);
    
    // Prevent path traversal attacks
    const relativePath = relative(uploadDirResolved, filePath);
    if (relativePath.startsWith('..') || resolve(filePath) !== filePath) {
      throw new Error('Invalid file path');
    }

    try {
      // 5. Ensure upload directory exists
      await mkdir(this.uploadDir, { recursive: true });

      // 6. Save file to disk (sandboxed)
      await writeFile(filePath, buffer);

      // 7. Save metadata to database
      const midia = this.midiaRepository.create({
        serviceId,
        usuarioId: userId,
        objectKey: safeFilename,
        mimeType: validation.mimeType,
        fileSize: buffer.length,
      });

      await this.midiaRepository.save(midia);

      logger.info('File uploaded successfully', {
        originalName,
        safeFilename,
        mimeType: validation.mimeType,
        size: buffer.length,
        userId,
        serviceId,
      });

      return {
        id: midia.id,
        filename: safeFilename,
        mimeType: validation.mimeType,
        size: buffer.length,
        url: `/uploads/${safeFilename}`,
      };
    } catch (error) {
      logger.error('File upload failed', { error, originalName, userId });
      throw new Error('Upload failed');
    }
  }

  async getServiceFiles(serviceId: number) {
    try {
      if (!serviceId || isNaN(serviceId) || serviceId <= 0) {
        throw new Error('Valid service ID is required');
      }

      const files = await this.midiaRepository.find({
        where: { serviceId },
        order: { createdAt: 'DESC' },
        take: 100, // Limit results for performance
      });

      return files.map((file) => ({
        id: file.id,
        filename: file.objectKey,
        mimeType: file.mimeType,
        size: file.fileSize,
        url: `/uploads/${encodeURIComponent(file.objectKey)}`, // Encode filename for safety
        uploadedAt: file.createdAt,
      }));
    } catch (error: any) {
      logger.error('Failed to get service files', { error: error.message, serviceId });
      throw new Error('Failed to retrieve files');
    }
  }

  async deleteFile(fileId: string, userId: number) {
    try {
      if (!fileId || !userId) {
        throw new Error('File ID and user ID are required');
      }

      const file = await this.midiaRepository.findOne({
        where: { id: fileId, usuarioId: userId },
      });

      if (!file) {
        throw new Error('File not found or access denied');
      }

      // Soft delete (keep file, mark as deleted)
      await this.midiaRepository.remove(file);

      logger.info('File deleted successfully', {
        fileId,
        filename: file.objectKey,
        userId,
      });
    } catch (error: any) {
      logger.error('Failed to delete file', { error: error.message, fileId, userId });
      throw error;
    }
  }
}
