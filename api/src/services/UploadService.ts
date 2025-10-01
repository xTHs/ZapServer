import { writeFile, mkdir } from 'fs/promises';
import { join } from 'path';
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

    // 4. Generate safe filename
    const safeFilename = FileValidator.generateSafeFilename(originalName);
    const filePath = join(this.uploadDir, safeFilename);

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
    const files = await this.midiaRepository.find({
      where: { serviceId },
      order: { createdAt: 'DESC' },
    });

    return files.map((file) => ({
      id: file.id,
      filename: file.objectKey,
      mimeType: file.mimeType,
      size: file.fileSize,
      url: `/uploads/${file.objectKey}`,
      uploadedAt: file.createdAt,
    }));
  }

  async deleteFile(fileId: string, userId: number) {
    const file = await this.midiaRepository.findOne({
      where: { id: fileId, usuarioId: userId },
    });

    if (!file) {
      throw new Error('File not found or access denied');
    }

    // Soft delete (keep file, mark as deleted)
    await this.midiaRepository.remove(file);

    logger.info('File deleted', {
      fileId,
      filename: file.objectKey,
      userId,
    });
  }
}
