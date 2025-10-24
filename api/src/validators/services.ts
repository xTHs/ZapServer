import { z } from 'zod';

export const searchServicesSchema = z.object({
  q: z.string()
    .max(100, 'Search query too long')
    .optional(),
  categoria_id: z.coerce.number()
    .positive('Category ID must be positive')
    .optional(),
  lat: z.coerce.number()
    .min(-90, 'Invalid latitude')
    .max(90, 'Invalid latitude')
    .optional(),
  lon: z.coerce.number()
    .min(-180, 'Invalid longitude')
    .max(180, 'Invalid longitude')
    .optional(),
  raio_km: z.coerce.number()
    .min(1, 'Radius must be at least 1km')
    .max(100, 'Radius cannot exceed 100km')
    .optional(),
  page: z.coerce.number()
    .min(1, 'Page must be at least 1')
    .max(1000, 'Page number too high')
    .default(1),
  pageSize: z.coerce.number()
    .min(1, 'Page size must be at least 1')
    .max(50, 'Page size cannot exceed 50')
    .default(20),
});

export const createServiceSchema = z.object({
  titulo: z.string()
    .min(5, 'Title must be at least 5 characters')
    .max(255, 'Title too long')
    .regex(/^[\w\s\u00c0-\u00ff.,!?-]+$/, 'Title contains invalid characters'),
  descricao: z.string()
    .max(2000, 'Description too long')
    .optional(),
  categoria_id: z.number()
    .positive('Category ID must be positive'),
  preco_estimado: z.number()
    .positive('Price must be positive')
    .max(999999.99, 'Price too high')
    .optional(),
  endereco_texto: z.string()
    .max(500, 'Address too long')
    .optional(),
  latitude: z.number()
    .min(-90, 'Invalid latitude')
    .max(90, 'Invalid latitude')
    .optional(),
  longitude: z.number()
    .min(-180, 'Invalid longitude')
    .max(180, 'Invalid longitude')
    .optional(),
  horario_previsto: z.string()
    .datetime('Invalid datetime format')
    .optional(),
});

export const availabilitySchema = z.object({
  servico_id: z.number()
    .positive('Service ID must be positive'),
  data: z.string()
    .date('Invalid date format'),
  janela: z.object({
    inicio: z.string()
      .regex(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/, 'Invalid time format'),
    fim: z.string()
      .regex(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/, 'Invalid time format'),
  }).optional(),
});

export const bookServiceSchema = z.object({
  servico_id: z.number()
    .positive('Service ID must be positive'),
  prestador_id: z.number()
    .positive('Provider ID must be positive')
    .optional(),
  horario_previsto: z.string()
    .datetime('Invalid datetime format')
    .refine((date) => new Date(date) > new Date(), {
      message: 'Scheduled time must be in the future'
    }),
});
