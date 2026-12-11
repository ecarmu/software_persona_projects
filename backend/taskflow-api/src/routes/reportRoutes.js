import { Router } from 'express';

export function createReportRouter(controller) {
  const router = Router();

  router.get('/completed', controller.getCompletedReport);
  router.get('/pending', controller.getPendingReport);
  router.get('/summary', controller.getSummaryReport);

  return router;
}
