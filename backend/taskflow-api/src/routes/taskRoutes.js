import { Router } from 'express';
import { validateTaskPayload } from '../middleware/validateTask.js';

export function createTaskRouter(controller) {
  const router = Router();

  router.get('/search', controller.searchTasks);
  router.get('/assignee/:name', controller.listByAssignee);

  router.get('/', controller.listTasks);
  router.post('/', validateTaskPayload('create'), controller.createTask);

  router.get('/:id', controller.getTaskById);
  router.put('/:id', validateTaskPayload('update'), controller.updateTask);
  router.patch('/:id', validateTaskPayload('update'), controller.updateTask);
  router.delete('/:id', controller.deleteTask);

  return router;
}
