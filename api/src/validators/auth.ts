import { z } from 'zod';

export const registerSchema = z.object({
  nome: z
    .string()
    .min(2, 'Name must be at least 2 characters')
    .max(255, 'Name too long')
    .regex(/^[a-zA-ZÀ-ÿ\s]+$/, 'Name contains invalid characters'),
  email: z.string().email('Invalid email format').max(255, 'Email too long'),
  telefone: z
    .string()
    .min(10, 'Phone number too short')
    .max(20, 'Phone number too long')
    .regex(/^[\d\s\(\)\-\+]+$/, 'Invalid phone format'),
  senha: z.string().min(6, 'Password must be at least 6 characters').max(128, 'Password too long'),
  tipo: z.enum(['cliente', 'prestador'], {
    errorMap: () => ({ message: 'Type must be cliente or prestador' }),
  }),
  latitude: z.number().min(-90, 'Invalid latitude').max(90, 'Invalid latitude').optional(),
  longitude: z.number().min(-180, 'Invalid longitude').max(180, 'Invalid longitude').optional(),
  raio_km: z
    .number()
    .min(1, 'Radius must be at least 1km')
    .max(100, 'Radius cannot exceed 100km')
    .optional(),
});

export const loginSchema = z.object({
  email: z.string().email('Invalid email format').max(255, 'Email too long'),
  senha: z.string().min(1, 'Password is required').max(128, 'Password too long'),
});

export const refreshSchema = z.object({
  refreshToken: z.string().min(1, 'Refresh token is required').max(1000, 'Invalid token format'),
});

export const updatePhoneSchema = z.object({
  telefone: z
    .string()
    .min(10, 'Phone number too short')
    .max(20, 'Phone number too long')
    .regex(/^[\d\s\(\)\-\+]+$/, 'Invalid phone format'),
});

export const updateProfileSchema = z.object({
  nome: z
    .string()
    .min(2, 'Name must be at least 2 characters')
    .max(255, 'Name too long')
    .regex(/^[a-zA-ZÀ-ÿ\s]+$/, 'Name contains invalid characters'),
});

export const updateUserTypeSchema = z.object({
  tipo: z.enum(['cliente', 'prestador'], {
    errorMap: () => ({ message: 'Type must be cliente or prestador' }),
  }),
});
