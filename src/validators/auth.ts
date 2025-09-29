import { z } from 'zod';

export const registerSchema = z.object({
  nome: z.string().min(2).max(255),
  email: z.string().email(),
  telefone: z.string().min(10).max(15),
  senha: z.string().min(6),
  tipo: z.enum(['cliente', 'prestador']),
  latitude: z.number().optional(),
  longitude: z.number().optional(),
  raio_km: z.number().min(1).max(100).optional(),
});

export const loginSchema = z.object({
  email: z.string().email(),
  senha: z.string().min(1),
});

export const refreshSchema = z.object({
  refreshToken: z.string(),
});
