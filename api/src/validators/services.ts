import { z } from 'zod';

export const searchServicesSchema = z.object({
  q: z.string().optional(),
  categoria_id: z.coerce.number().optional(),
  lat: z.coerce.number().optional(),
  lon: z.coerce.number().optional(),
  raio_km: z.coerce.number().min(1).max(100).optional(),
  page: z.coerce.number().min(1).default(1),
  pageSize: z.coerce.number().min(1).max(50).default(20),
});

export const createServiceSchema = z.object({
  titulo: z.string().min(5).max(255),
  descricao: z.string().optional(),
  categoria_id: z.number(),
  preco_estimado: z.number().positive().optional(),
  endereco_texto: z.string().optional(),
  latitude: z.number().optional(),
  longitude: z.number().optional(),
  horario_previsto: z.string().datetime().optional(),
});

export const availabilitySchema = z.object({
  servico_id: z.number(),
  data: z.string().date(),
  janela: z.object({
    inicio: z.string().time(),
    fim: z.string().time(),
  }),
});

export const bookServiceSchema = z.object({
  servico_id: z.number(),
  prestador_id: z.number().optional(),
  horario_previsto: z.string().datetime(),
});
