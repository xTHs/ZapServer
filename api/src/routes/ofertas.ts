import { Router } from 'express';
import { OfertaController } from '../controllers/OfertaController';
import { authenticate } from '../middlewares/auth';
import { validateRequest } from '../middlewares/validation';
import { z } from 'zod';

const router = Router();

const createOfertaSchema = z.object({
  servicoId: z.number().int().positive(),
  precoInicial: z.number().positive(),
  descricao: z.string().optional(),
});

const finalPriceSchema = z.object({
  precoFinal: z.number().positive(),
});

// Criar oferta
router.post('/', authenticate, validateRequest(createOfertaSchema), OfertaController.create);

// Aceitar oferta
router.post('/:id/accept', authenticate, OfertaController.accept);

// Enviar preço final
router.post('/:id/final-price', authenticate, validateRequest(finalPriceSchema), OfertaController.sendFinalPrice);

// Aceitar preço final
router.post('/:id/accept-final', authenticate, OfertaController.acceptFinalPrice);

// Listar ofertas de um serviço
router.get('/service/:servicoId', authenticate, OfertaController.getByService);

export default router;