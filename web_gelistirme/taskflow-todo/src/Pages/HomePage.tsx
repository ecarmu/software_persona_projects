import { useEffect, useMemo, useState } from 'react';
import { EditTaskModal } from '../Components/EditTaskModal';
import { Navbar } from '../Components/Navbar';
import { StatsCards } from '../Components/StatsCards';
import { TaskFilterBar } from '../Components/TaskFilterBar';
import { TaskForm } from '../Components/TaskForm';
import { TaskList } from '../Components/TaskList';
import type {
  ITask,
  ITaskFormInput,
  TaskCategory,
  TaskStatusFilter,
} from '../Interfaces/ITask';

const STORAGE_KEY = 'taskflow_tasks_v1';

function createInitialTasks(): ITask[] {
  const now = new Date().toISOString();
  return [
    {
      id: 'demo-1',
      title: 'React + Tailwind CSS ile proje iskeletini kur',
      description:
        'Components, Pages ve Interfaces klasörlerini oluşturup tip güvenli yapıyı tamamla.',
      category: 'Eğitim',
      priority: 'high',
      completed: true,
      dueDate: '2026-12-11',
      createdAt: now,
      updatedAt: now,
    },
    {
      id: 'demo-2',
      title: 'LocalStorage CRUD işlemlerini test et',
      description:
        'Ekleme, listeleme, güncelleme ve silme işlemlerinin sayfa yenilenince kalıcı olduğunu doğrula.',
      category: 'İş',
      priority: 'high',
      completed: false,
      dueDate: '2026-12-12',
      createdAt: now,
      updatedAt: now,
    },
    {
      id: 'demo-3',
      title: 'Ekran görüntüsünü alıp GitHub reposuna yükle',
      description:
        'Projenin çalışan halinden ekran görüntüsü al ve public repository üzerinden paylaş.',
      category: 'Eğitim',
      priority: 'medium',
      completed: false,
      dueDate: '2026-12-13',
      createdAt: now,
      updatedAt: now,
    },
    {
      id: 'demo-4',
      title: 'Netlify üzerinden canlı yayına al',
      description:
        'npm run build çıktısını Netlify ile yayınla ve teslim formuna URL ekle.',
      category: 'İş',
      priority: 'low',
      completed: false,
      dueDate: '2026-12-14',
      createdAt: now,
      updatedAt: now,
    },
  ];
}

function loadTasksFromStorage(): ITask[] {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) {
      return createInitialTasks();
    }
    const parsed: unknown = JSON.parse(raw);
    if (Array.isArray(parsed)) {
      return parsed as ITask[];
    }
    return createInitialTasks();
  } catch {
    return createInitialTasks();
  }
}

export function HomePage() {
  const [tasks, setTasks] = useState<ITask[]>(loadTasksFromStorage);
  const [searchQuery, setSearchQuery] = useState('');
  const [statusFilter, setStatusFilter] = useState<TaskStatusFilter>('all');
  const [categoryFilter, setCategoryFilter] = useState<TaskCategory | 'Tümü'>(
    'Tümü',
  );
  const [editingTask, setEditingTask] = useState<ITask | null>(null);

  useEffect(() => {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(tasks));
  }, [tasks]);

  const handleAddTask = (input: ITaskFormInput) => {
    const now = new Date().toISOString();
    const newTask: ITask = {
      id:
        typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function'
          ? crypto.randomUUID()
          : `${Date.now()}-${Math.random().toString(16).slice(2)}`,
      title: input.title,
      description: input.description,
      category: input.category,
      priority: input.priority,
      completed: false,
      dueDate: input.dueDate,
      createdAt: now,
      updatedAt: now,
    };
    setTasks((prev) => [newTask, ...prev]);
  };

  const handleToggleComplete = (id: string) => {
    const now = new Date().toISOString();
    setTasks((prev) =>
      prev.map((task) =>
        task.id === id
          ? { ...task, completed: !task.completed, updatedAt: now }
          : task,
      ),
    );
  };

  const handleUpdateTask = (id: string, updates: ITaskFormInput) => {
    const now = new Date().toISOString();
    setTasks((prev) =>
      prev.map((task) =>
        task.id === id
          ? {
              ...task,
              title: updates.title,
              description: updates.description,
              category: updates.category,
              priority: updates.priority,
              dueDate: updates.dueDate,
              updatedAt: now,
            }
          : task,
      ),
    );
    setEditingTask(null);
  };

  const handleDeleteTask = (id: string) => {
    setTasks((prev) => prev.filter((task) => task.id !== id));
  };

  const handleClearCompleted = () => {
    setTasks((prev) => prev.filter((task) => !task.completed));
  };

  const handleResetDemo = () => {
    setTasks(createInitialTasks());
    setSearchQuery('');
    setStatusFilter('all');
    setCategoryFilter('Tümü');
  };

  const completedCount = useMemo(
    () => tasks.filter((t) => t.completed).length,
    [tasks],
  );
  const pendingCount = tasks.length - completedCount;

  const filteredTasks = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    return tasks.filter((task) => {
      if (statusFilter === 'pending' && task.completed) return false;
      if (statusFilter === 'completed' && !task.completed) return false;
      if (categoryFilter !== 'Tümü' && task.category !== categoryFilter) {
        return false;
      }
      if (!q) return true;
      return (
        task.title.toLowerCase().includes(q) ||
        task.description.toLowerCase().includes(q) ||
        task.category.toLowerCase().includes(q)
      );
    });
  }, [tasks, searchQuery, statusFilter, categoryFilter]);

  return (
    <div className="min-h-screen bg-slate-50">
      <Navbar
        totalCount={tasks.length}
        completedCount={completedCount}
        onResetDemo={handleResetDemo}
      />

      <main className="mx-auto max-w-5xl space-y-6 px-4 py-6 sm:px-6">
        <StatsCards
          totalCount={tasks.length}
          pendingCount={pendingCount}
          completedCount={completedCount}
        />

        <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
          <div className="lg:col-span-5">
            <TaskForm onAddTask={handleAddTask} />
          </div>

          <div className="space-y-4 lg:col-span-7">
            <TaskFilterBar
              searchQuery={searchQuery}
              onSearchChange={setSearchQuery}
              statusFilter={statusFilter}
              onStatusChange={setStatusFilter}
              categoryFilter={categoryFilter}
              onCategoryChange={setCategoryFilter}
              completedCount={completedCount}
              onClearCompleted={handleClearCompleted}
            />

            <TaskList
              tasks={filteredTasks}
              onToggleComplete={handleToggleComplete}
              onEditClick={setEditingTask}
              onDelete={handleDeleteTask}
            />
          </div>
        </div>
      </main>

      {editingTask && (
        <EditTaskModal
          task={editingTask}
          onSave={handleUpdateTask}
          onClose={() => setEditingTask(null)}
        />
      )}
    </div>
  );
}
