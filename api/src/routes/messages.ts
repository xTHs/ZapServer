import { Router } from 'express';
import { MessageController } from '@/controllers/MessageController';
import { authenticate } from '@/middlewares/auth';
import { validate } from '@/middlewares/validation';
import { getMessagesSchema } from '@/validators/messages';

const router = Router();
const messageController = new MessageController();

router.get('/:serviceId', authenticate, validate(getMessagesSchema), messageController.getMessages);

export default router;
