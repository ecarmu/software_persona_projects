import { ClipboardList } from 'lucide-react';
import type { ITask } from '../Interfaces/ITask';
import { TaskItem } from './TaskItem';

interface TaskListProps {
  tasks: ITask[];
  onToggleComplete: (id: string) => void;
  onEditClick: (task: ITask) => void;
  onDelete: (id: string) => void;
}

export function TaskList({
  tasks,
  onToggleComplete,
  onEditClick,
  onDelete,
}: TaskListProps) {
  if (tasks.length === 0) {
    return (
      <div className="flex flex-col items-center justify-center rounded-2xl border border-dashed border-slate-300 bg-white px-6 py-12 text-center">
        <div className="rounded-2xl bg-slate-100 p-3 text-slate-500">
          <ClipboardList className="h-7 w-7" />
        </div>
        <h3 className="mt-3 text-sm font-bold text-slate-800">
          Gösterilecek görev bulunamadı
        </h3>
        <p className="mt-1 max-w-sm text-xs text-slate-500">
          Yeni bir görev ekleyebilir veya arama/filtreleme seçeneklerini sıfırlayabilirsiniz.
        </p>
      </div>
    );
  }

  return (
    <div className="space-y-3">
      {tasks.map((task) => (
        <TaskItem
          key={task.id}
          task={task}
          onToggleComplete={onToggleComplete}
          onEditClick={onEditClick}
          onDelete={onDelete}
        />
      ))}
    </div>
  );
}
