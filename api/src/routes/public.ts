import { Router } from 'express';
import { PublicController } from '@/controllers/PublicController';
import { ServiceController } from '@/controllers/ServiceController';

const router = Router();
const publicController = new PublicController();
const serviceController = new ServiceController();

router.get('/landing', publicController.getLanding);

router.get('/services/carousel', serviceController.getCarousel);

router.get('/menu', publicController.getMenu);

router.get('/links', publicController.getLinks);

router.get('/breadcrumbs', publicController.getBreadcrumbs);

export default router;
