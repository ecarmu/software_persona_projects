export function createReportController(taskStore) {
  return {
    /**
     * GET /api/reports/completed
     */
    async getCompletedReport(req, res) {
      const tasks = await taskStore.getAll();
      const completed = tasks.filter((t) => t.status === 'completed');

      return res.status(200).json({
        success: true,
        count: completed.length,
        data: completed,
      });
    },

    /**
     * GET /api/reports/pending
     */
    async getPendingReport(req, res) {
      const tasks = await taskStore.getAll();
      const pending = tasks.filter((t) => t.status !== 'completed');

      return res.status(200).json({
        success: true,
        count: pending.length,
        data: pending,
      });
    },

    /**
     * GET /api/reports/summary
     */
    async getSummaryReport(req, res) {
      const tasks = await taskStore.getAll();

      const byStatus = {
        pending: 0,
        in_progress: 0,
        completed: 0,
      };
      const byPriority = {
        low: 0,
        medium: 0,
        high: 0,
      };
      const byAssignee = {};

      for (const task of tasks) {
        if (byStatus[task.status] !== undefined) {
          byStatus[task.status] += 1;
        }
        if (byPriority[task.priority] !== undefined) {
          byPriority[task.priority] += 1;
        }
        byAssignee[task.assignee] = (byAssignee[task.assignee] || 0) + 1;
      }

      return res.status(200).json({
        success: true,
        data: {
          totalTasks: tasks.length,
          byStatus,
          byPriority,
          byAssignee,
          generatedAt: new Date().toISOString(),
        },
      });
    },
  };
}
