import { z } from 'zod';

export const getMessagesSchema = z.object({
  serviceId: z.coerce.number().positive('Service ID must be positive'),
  cursor: z.string().datetime().optional(),
  limit: z.coerce
    .number()
    .min(1, 'Limit must be at least 1')
    .max(100, 'Limit cannot exceed 100')
    .default(20),
});

export const sendMessageSchema = z.object({
  service_id: z.number().positive('Service ID must be positive'),
  texto: z.string().min(1, 'Message cannot be empty').max(1000, 'Message too long'),
  destinatario_id: z.number().positive().optional(),
});
