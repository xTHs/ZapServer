import { z } from 'zod';

export const getMessagesSchema = z.object({
  serviceId: z.coerce.number(),
  cursor: z.string().optional(),
  limit: z.coerce.number().min(1).max(100).default(20),
});
