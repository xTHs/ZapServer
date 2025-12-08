import { z } from 'zod';

export const idParamSchema = z.object({
  id: z.coerce.number().positive('ID must be positive'),
});

export const paginationSchema = z.object({
  page: z.coerce.number().min(1).max(1000).default(1),
  pageSize: z.coerce.number().min(1).max(50).default(20),
});

export const updateServiceSchema = z.object({
  titulo: z.string().min(5).max(255).optional(),
  descricao: z.string().max(2000).optional(),
  categoria_id: z.number().positive().optional(),
  preco_estimado: z.number().positive().max(999999.99).optional(),
  endereco_texto: z.string().max(500).optional(),
  latitude: z.number().min(-90).max(90).optional(),
  longitude: z.number().min(-180).max(180).optional(),
  horario_previsto: z.string().datetime().optional(),
});
