const PRIORITY_WEIGHT = { high: 3, medium: 2, low: 1 };

export function createTaskController(taskStore) {
  return {
    /**
     * GET /api/tasks (ve /tasks)
     * Opsiyonel filtreler: status, priority, assignee, project, sort, page, limit
     */
    async listTasks(req, res) {
      let tasks = await taskStore.getAll();
      const { status, priority, assignee, project, sort, page, limit } =
        req.query;

      if (status) {
        tasks = tasks.filter(
          (t) => t.status.toLowerCase() === String(status).toLowerCase(),
        );
      }

      if (priority) {
        tasks = tasks.filter(
          (t) => t.priority.toLowerCase() === String(priority).toLowerCase(),
        );
      }

      if (assignee) {
        tasks = tasks.filter(
          (t) => t.assignee.toLowerCase() === String(assignee).toLowerCase(),
        );
      }

      if (project) {
        tasks = tasks.filter(
          (t) => t.project.toLowerCase() === String(project).toLowerCase(),
        );
      }

      if (sort) {
        const sortKey = String(sort).replace(/^-/, '');
        const descending = String(sort).startsWith('-');
        tasks = [...tasks].sort((a, b) => {
          let cmp = 0;
          if (sortKey === 'priority') {
            cmp =
              (PRIORITY_WEIGHT[a.priority] || 0) -
              (PRIORITY_WEIGHT[b.priority] || 0);
          } else {
            cmp = String(a[sortKey] || '').localeCompare(
              String(b[sortKey] || ''),
            );
          }
          return descending ? -cmp : cmp;
        });
      }

      const totalCount = tasks.length;

      if (page !== undefined || limit !== undefined) {
        const pageNum = Math.max(1, Number.parseInt(page || '1', 10) || 1);
        const limitNum = Math.max(
          1,
          Math.min(100, Number.parseInt(limit || '10', 10) || 10),
        );
        const start = (pageNum - 1) * limitNum;
        const paginated = tasks.slice(start, start + limitNum);

        return res.status(200).json({
          success: true,
          count: paginated.length,
          totalCount,
          pagination: {
            page: pageNum,
            limit: limitNum,
            totalPages: Math.max(1, Math.ceil(totalCount / limitNum)),
          },
          data: paginated,
        });
      }

      return res.status(200).json({
        success: true,
        count: totalCount,
        data: tasks,
      });
    },

    /**
     * GET /api/tasks/search?keyword=...
     */
    async searchTasks(req, res) {
      const keyword = String(req.query.keyword || '')
        .trim()
        .toLowerCase();

      if (!keyword) {
        return res.status(400).json({
          success: false,
          message: 'Arama yapmak için keyword parametresi zorunludur.',
        });
      }

      const tasks = await taskStore.getAll();
      const matched = tasks.filter(
        (task) =>
          task.title.toLowerCase().includes(keyword) ||
          task.description.toLowerCase().includes(keyword) ||
          task.project.toLowerCase().includes(keyword) ||
          task.assignee.toLowerCase().includes(keyword),
      );

      return res.status(200).json({
        success: true,
        keyword,
        count: matched.length,
        data: matched,
      });
    },

    /**
     * GET /api/tasks/assignee/:name
     */
    async listByAssignee(req, res) {
      const name = String(req.params.name || '')
        .trim()
        .toLowerCase();
      const tasks = await taskStore.getAll();
      const matched = tasks.filter(
        (task) => task.assignee.toLowerCase() === name,
      );

      return res.status(200).json({
        success: true,
        assignee: req.params.name,
        count: matched.length,
        data: matched,
      });
    },

    /**
     * GET /api/tasks/:id
     */
    async getTaskById(req, res) {
      const task = await taskStore.getById(req.params.id);
      if (!task) {
        return res.status(404).json({
          success: false,
          message: `ID=${req.params.id} olan görev bulunamadı.`,
        });
      }

      return res.status(200).json({
        success: true,
        data: task,
      });
    },

    /**
     * POST /api/tasks
     */
    async createTask(req, res) {
      const created = await taskStore.create(req.body);
      return res.status(201).json({
        success: true,
        message: 'Görev başarıyla oluşturuldu.',
        data: created,
      });
    },

    /**
     * PUT / PATCH /api/tasks/:id
     */
    async updateTask(req, res) {
      const updated = await taskStore.update(req.params.id, req.body);
      if (!updated) {
        return res.status(404).json({
          success: false,
          message: `Güncellenecek görev (ID=${req.params.id}) bulunamadı.`,
        });
      }

      return res.status(200).json({
        success: true,
        message: 'Görev başarıyla güncellendi.',
        data: updated,
      });
    },

    /**
     * DELETE /api/tasks/:id
     */
    async deleteTask(req, res) {
      const deleted = await taskStore.remove(req.params.id);
      if (!deleted) {
        return res.status(404).json({
          success: false,
          message: `Silinecek görev (ID=${req.params.id}) bulunamadı.`,
        });
      }

      return res.status(200).json({
        success: true,
        message: 'Görev başarıyla silindi.',
        data: deleted,
      });
    },
  };
}
