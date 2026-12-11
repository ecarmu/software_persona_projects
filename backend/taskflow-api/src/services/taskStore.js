import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

export const DEFAULT_DATA_FILE = path.resolve(__dirname, '../data/tasks.json');

/**
 * JSON dosya tabanli gorev veri deposu.
 */
export class TaskStore {
  constructor(dataFilePath = DEFAULT_DATA_FILE) {
    this.dataFilePath = dataFilePath;
  }

  async _readAll() {
    try {
      const raw = await fs.readFile(this.dataFilePath, 'utf-8');
      const parsed = JSON.parse(raw);
      return Array.isArray(parsed) ? parsed : [];
    } catch (error) {
      if (error.code === 'ENOENT') {
        await this._writeAll([]);
        return [];
      }
      throw error;
    }
  }

  async _writeAll(tasks) {
    await fs.mkdir(path.dirname(this.dataFilePath), { recursive: true });
    await fs.writeFile(
      this.dataFilePath,
      `${JSON.stringify(tasks, null, 2)}\n`,
      'utf-8',
    );
  }

  async getAll() {
    return this._readAll();
  }

  async getById(id) {
    const tasks = await this._readAll();
    return tasks.find((task) => task.id === String(id)) || null;
  }

  async create(payload) {
    const tasks = await this._readAll();
    const numericIds = tasks
      .map((t) => Number.parseInt(t.id, 10))
      .filter((n) => Number.isFinite(n));
    const nextId = numericIds.length > 0 ? Math.max(...numericIds) + 1 : 1;
    const now = new Date().toISOString();

    const newTask = {
      id: String(nextId),
      title: payload.title.trim(),
      description: payload.description.trim(),
      project: payload.project?.trim() || 'Genel',
      assignee: payload.assignee.trim(),
      status: payload.status || 'pending',
      priority: payload.priority,
      createdAt: now,
      updatedAt: now,
    };

    tasks.push(newTask);
    await this._writeAll(tasks);
    return newTask;
  }

  async update(id, updates) {
    const tasks = await this._readAll();
    const index = tasks.findIndex((task) => task.id === String(id));
    if (index === -1) {
      return null;
    }

    const existing = tasks[index];
    const updatedTask = {
      ...existing,
      ...(updates.title !== undefined && { title: updates.title.trim() }),
      ...(updates.description !== undefined && {
        description: updates.description.trim(),
      }),
      ...(updates.project !== undefined && {
        project: updates.project.trim() || 'Genel',
      }),
      ...(updates.assignee !== undefined && {
        assignee: updates.assignee.trim(),
      }),
      ...(updates.status !== undefined && { status: updates.status }),
      ...(updates.priority !== undefined && { priority: updates.priority }),
      updatedAt: new Date().toISOString(),
    };

    tasks[index] = updatedTask;
    await this._writeAll(tasks);
    return updatedTask;
  }

  async remove(id) {
    const tasks = await this._readAll();
    const index = tasks.findIndex((task) => task.id === String(id));
    if (index === -1) {
      return null;
    }

    const [deletedTask] = tasks.splice(index, 1);
    await this._writeAll(tasks);
    return deletedTask;
  }
}
