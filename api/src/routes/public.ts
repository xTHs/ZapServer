import { Router } from 'express';
import { PublicController } from '@/controllers/PublicController';
import { ServiceController } from '@/controllers/ServiceController';
import { validate } from '@/middlewares/validation';
import { searchServicesSchema } from '@/validators/services';

const router = Router();
const publicController = new PublicController();
const serviceController = new ServiceController();

// Landing page data
router.get('/landing', publicController.getLanding);

// Public service routes (no authentication required)
router.get('/services/carousel', serviceController.getCarousel);
router.get('/services/search', validate(searchServicesSchema), serviceController.search);
router.get('/services/:id', serviceController.getById);

// Navigation and metadata
router.get('/menu', publicController.getMenu);
router.get('/links', publicController.getLinks);
router.get('/breadcrumbs', publicController.getBreadcrumbs);
router.get('/categories', publicController.getCategories);

export default router;
