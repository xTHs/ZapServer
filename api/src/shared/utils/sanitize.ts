export const sanitizeForLog = (value: unknown): string => {
  if (typeof value !== 'string') return String(value);
  return value.replace(/[\r\n\t]/g, ' ').substring(0, 1000);
};

export const maskSensitiveData = (data: string, visibleChars: number = 4): string => {
  if (data.length <= visibleChars) return '***';
  return data.slice(0, visibleChars) + '*'.repeat(Math.min(data.length - visibleChars, 10));
};

export const sanitizeLogData = (data: Record<string, any>): Record<string, any> => {
  const sensitiveKeys = ['senha', 'password', 'token', 'secret', 'authorization', 'cookie', 'senhaHash'];
  const sanitized: Record<string, any> = {};
  
  for (const [key, value] of Object.entries(data)) {
    if (sensitiveKeys.some(k => key.toLowerCase().includes(k))) {
      sanitized[key] = '[REDACTED]';
    } else if (typeof value === 'object' && value !== null) {
      sanitized[key] = sanitizeLogData(value);
    } else {
      sanitized[key] = value;
    }
  }
  
  return sanitized;
};
