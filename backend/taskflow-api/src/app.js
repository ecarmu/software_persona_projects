import express from 'express';
import { createReportController } from './controllers/reportController.js';
import { createTaskController } from './controllers/taskController.js';
import { errorHandler, notFoundHandler } from './middleware/errorHandler.js';
import { createLoggerMiddleware } from './middleware/logger.js';
import { createReportRouter } from './routes/reportRoutes.js';
import { createTaskRouter } from './routes/taskRoutes.js';
import { TaskStore } from './services/taskStore.js';

export function createApp(options = {}) {
  const app = express();
  const taskStore = new TaskStore(options.dataFilePath);

  const taskController = createTaskController(taskStore);
  const reportController = createReportController(taskStore);

  app.use(express.json());
  app.use(
    createLoggerMiddleware({
      logFilePath: options.logFilePath,
      silentConsole: options.silentConsole,
    }),
  );

  app.get('/', (req, res) => {
    res.status(200).json({
      success: true,
      service: 'TaskFlow — Görev ve Proje Yönetim Sistemi API',
      version: '1.0.0',
      endpoints: {
        tasks: '/api/tasks (veya /tasks)',
        search: '/api/tasks/search?keyword=backend',
        byAssignee: '/api/tasks/assignee/:name',
        reports: '/api/reports/summary (completed, pending, summary)',
        health: '/health',
      },
    });
  });

  app.get('/health', (req, res) => {
    res.status(200).json({
      success: true,
      status: 'UP',
      timestamp: new Date().toISOString(),
    });
  });

  const taskRouter = createTaskRouter(taskController);
  const reportRouter = createReportRouter(reportController);

  app.use('/api/tasks', taskRouter);
  app.use('/tasks', taskRouter);

  app.use('/api/reports', reportRouter);
  app.use('/reports', reportRouter);

  app.use(notFoundHandler);
  app.use(errorHandler);

  return app;
}
