import { createHash } from 'crypto';
import { readFile } from 'fs/promises';

interface FileValidationResult {
  isValid: boolean;
  mimeType: string;
  actualExtension: string;
  threats: string[];
}

export class FileValidator {
  // Magic bytes for file type detection
  private static readonly MAGIC_BYTES = {
    'image/jpeg': [0xff, 0xd8, 0xff],
    'image/png': [0x89, 0x50, 0x4e, 0x47],
    'image/gif': [0x47, 0x49, 0x46],
    'image/webp': [0x52, 0x49, 0x46, 0x46],
    'application/pdf': [0x25, 0x50, 0x44, 0x46],
    'text/plain': [],
  };

  // Dangerous patterns in files
  private static readonly MALICIOUS_PATTERNS = [
    /<script[\s\S]*?>[\s\S]*?<\/script>/gi,
    /javascript:/gi,
    /vbscript:/gi,
    /onload\s*=/gi,
    /onerror\s*=/gi,
    /onclick\s*=/gi,
    /eval\s*\(/gi,
    /document\.write/gi,
    /window\.location/gi,
    /%3Cscript/gi,
    /&lt;script/gi,
    /\x00/g, // Null bytes
    /\.\.\/|\.\.\\/, // Path traversal
  ];

  static async validateFile(buffer: Buffer, originalName: string): Promise<FileValidationResult> {
    const threats: string[] = [];

    // 1. Detect real file type by magic bytes
    const detectedType = this.detectFileType(buffer);

    // 2. Validate file extension matches content
    const declaredExt = this.getExtension(originalName);
    const expectedExt = this.getExpectedExtension(detectedType);

    if (declaredExt !== expectedExt) {
      threats.push(`Extension mismatch: declared ${declaredExt}, actual ${expectedExt}`);
    }

    // 3. Scan for malicious content
    const maliciousContent = this.scanForMaliciousContent(buffer);
    threats.push(...maliciousContent);

    // 4. Additional validations
    if (buffer.length > 10 * 1024 * 1024) {
      // 10MB limit
      threats.push('File too large');
    }

    if (buffer.length === 0) {
      threats.push('Empty file');
    }

    // 5. PDF specific validation
    if (detectedType === 'application/pdf') {
      const pdfThreats = this.validatePDF(buffer);
      threats.push(...pdfThreats);
    }

    return {
      isValid: threats.length === 0,
      mimeType: detectedType,
      actualExtension: expectedExt,
      threats,
    };
  }

  private static detectFileType(buffer: Buffer): string {
    for (const [mimeType, signature] of Object.entries(this.MAGIC_BYTES)) {
      if (signature.length === 0) continue;

      if (signature.every((byte, index) => buffer[index] === byte)) {
        return mimeType;
      }
    }

    return 'application/octet-stream';
  }

  private static scanForMaliciousContent(buffer: Buffer): string[] {
    const threats: string[] = [];
    const content = buffer.toString('utf8');
    const hexContent = buffer.toString('hex');

    // Scan text content
    for (const pattern of this.MALICIOUS_PATTERNS) {
      if (pattern.test(content)) {
        threats.push(`Malicious pattern detected: ${pattern.source}`);
      }
    }

    // Check for embedded executables
    if (hexContent.includes('4d5a')) {
      // MZ header (PE executable)
      threats.push('Embedded executable detected');
    }

    // Check for suspicious metadata
    if (content.includes('<?xml') && content.includes('script')) {
      threats.push('Suspicious XML with script content');
    }

    return threats;
  }

  private static validatePDF(buffer: Buffer): string[] {
    const threats: string[] = [];
    const content = buffer.toString('utf8');

    // PDF-specific threats
    const pdfThreats = [
      /\/JavaScript/gi,
      /\/JS/gi,
      /\/Action/gi,
      /\/OpenAction/gi,
      /\/Launch/gi,
      /\/EmbeddedFile/gi,
      /\/XFA/gi,
    ];

    for (const threat of pdfThreats) {
      if (threat.test(content)) {
        threats.push(`PDF threat detected: ${threat.source}`);
      }
    }

    return threats;
  }

  private static getExtension(filename: string): string {
    return filename.split('.').pop()?.toLowerCase() || '';
  }

  private static getExpectedExtension(mimeType: string): string {
    const mimeToExt: Record<string, string> = {
      'image/jpeg': 'jpg',
      'image/png': 'png',
      'image/gif': 'gif',
      'image/webp': 'webp',
      'application/pdf': 'pdf',
      'text/plain': 'txt',
    };

    return mimeToExt[mimeType] || 'bin';
  }

  static generateSafeFilename(originalName: string): string {
    const ext = this.getExtension(originalName);
    const timestamp = Date.now();
    const random = createHash('sha256')
      .update(originalName + timestamp)
      .digest('hex')
      .substring(0, 8);

    return `${timestamp}_${random}.${ext}`;
  }
}
