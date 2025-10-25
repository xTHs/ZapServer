import { createHash } from 'crypto';
// import { readFile } from 'fs/promises';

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
    /\u0000/g, // Null bytes
    /\.\.\/|\.\.\\/, // Path traversal
  ];

  static async validateFile(buffer: Buffer, originalName: string): Promise<FileValidationResult> {
    try {
      if (!buffer || !originalName) {
        throw new Error('Buffer and filename are required');
      }

      const threats: string[] = [];

      // 1. Basic size validation (early exit for performance)
      if (buffer.length === 0) {
        threats.push('Empty file');
        return { isValid: false, mimeType: 'unknown', actualExtension: '', threats };
      }

      if (buffer.length > 10 * 1024 * 1024) {
        threats.push('File too large');
        return { isValid: false, mimeType: 'unknown', actualExtension: '', threats };
      }

      // 2. Detect real file type by magic bytes
      const detectedType = this.detectFileType(buffer);

      // 3. Validate file extension matches content
      const declaredExt = this.getExtension(originalName);
      const expectedExt = this.getExpectedExtension(detectedType);

      if (declaredExt !== expectedExt && detectedType !== 'application/octet-stream') {
        threats.push(`Extension mismatch: declared ${declaredExt}, actual ${expectedExt}`);
      }

      // 4. Optimized malicious content scan (limit scan size for performance)
      const scanSize = Math.min(buffer.length, 1024 * 1024); // Max 1MB scan
      const scanBuffer = buffer.subarray(0, scanSize);
      const maliciousContent = this.scanForMaliciousContent(scanBuffer);
      threats.push(...maliciousContent);

      // 5. PDF specific validation (only if PDF)
      if (detectedType === 'application/pdf') {
        const pdfThreats = this.validatePDF(scanBuffer);
        threats.push(...pdfThreats);
      }

      return {
        isValid: threats.length === 0,
        mimeType: detectedType,
        actualExtension: expectedExt,
        threats,
      };
    } catch (error: any) {
      return {
        isValid: false,
        mimeType: 'unknown',
        actualExtension: '',
        threats: [`Validation error: ${error.message}`],
      };
    }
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
    try {
      const threats: string[] = [];

      // Limit content size for performance
      const maxScanSize = 512 * 1024; // 512KB
      const scanBuffer = buffer.length > maxScanSize ? buffer.subarray(0, maxScanSize) : buffer;

      const content = scanBuffer.toString('utf8', 0, Math.min(scanBuffer.length, 100000)); // Limit string conversion

      // Optimized pattern matching
      for (const pattern of this.MALICIOUS_PATTERNS) {
        try {
          if (pattern.test(content)) {
            threats.push(`Malicious pattern detected`);
            break; // Stop on first match for performance
          }
        } catch (regexError) {
          // Skip problematic regex
          continue;
        }
      }

      // Check for embedded executables (optimized)
      const header = scanBuffer.subarray(0, 4);
      if (header[0] === 0x4d && header[1] === 0x5a) {
        threats.push('Embedded executable detected');
      }

      // Quick XML check
      if (content.startsWith('<?xml') && content.includes('script')) {
        threats.push('Suspicious XML with script content');
      }

      return threats;
    } catch (error) {
      return ['Content scan failed'];
    }
  }

  private static validatePDF(buffer: Buffer): string[] {
    try {
      const threats: string[] = [];

      // Limit PDF scan size for performance
      const maxPdfScan = 256 * 1024; // 256KB
      const scanSize = Math.min(buffer.length, maxPdfScan);
      const content = buffer.toString('utf8', 0, scanSize);

      // Quick PDF threat detection
      const dangerousKeywords = [
        '/JavaScript',
        '/JS',
        '/Action',
        '/OpenAction',
        '/Launch',
        '/EmbeddedFile',
        '/XFA',
      ];

      for (const keyword of dangerousKeywords) {
        if (content.includes(keyword)) {
          threats.push('PDF contains potentially dangerous content');
          break; // Stop on first match
        }
      }

      return threats;
    } catch (error) {
      return ['PDF validation failed'];
    }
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
    try {
      // Sanitize original name
      const safeName = originalName.replace(/[^a-zA-Z0-9.-]/g, '_');
      const ext = this.getExtension(safeName);
      const timestamp = Date.now();
      const random = createHash('sha256')
        .update(safeName + timestamp + Math.random())
        .digest('hex')
        .substring(0, 8);

      return `${timestamp}_${random}.${ext}`;
    } catch (error) {
      // Fallback to timestamp only
      return `${Date.now()}.bin`;
    }
  }
}
