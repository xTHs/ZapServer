import { Router } from 'express';

// Import route modules
import authRoutes from './auth';
import serviceRoutes from './services';
import publicRoutes from './public';
import messageRoutes from './messages';
import scheduleRoutes from './schedule';
import paymentRoutes from './payments';
import paymentMethodRoutes from './paymentMethods';
import uploadRoutes from './uploads';
import ofertaRoutes from './ofertas';

const router = Router();

// Public routes (no auth required)
router.use('/public', publicRoutes);

// Authentication routes
router.use('/auth', authRoutes);

// Service-related routes
router.use('/services', serviceRoutes);
router.use('/ofertas', ofertaRoutes);
router.use('/messages', messageRoutes); // Fixed: separate messages from services
router.use('/schedule', scheduleRoutes);
router.use('/uploads', uploadRoutes);

// Payment routes
router.use('/payments', paymentRoutes);
router.use('/payment-methods', paymentMethodRoutes);

export default router;
