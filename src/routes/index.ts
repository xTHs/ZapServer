import { Router } from 'express';
import authRoutes from './auth';
import serviceRoutes from './services';
import publicRoutes from './public';
import messageRoutes from './messages';
import scheduleRoutes from './schedule';
import paymentRoutes from './payments';
import paymentMethodRoutes from './paymentMethods';
import uploadRoutes from './uploads';

const router = Router();

router.use('/auth', authRoutes);
router.use('/services', serviceRoutes);
router.use('/services', messageRoutes);
router.use('/schedule', scheduleRoutes);
router.use('/payments', paymentRoutes);
router.use('/payment-methods', paymentMethodRoutes);
router.use('/uploads', uploadRoutes);
router.use('/public', publicRoutes);

export default router;
