import { Calendar, Check, Pencil, Trash2 } from 'lucide-react';
import type { ITask, TaskPriority } from '../Interfaces/ITask';

interface TaskItemProps {
  task: ITask;
  onToggleComplete: (id: string) => void;
  onEditClick: (task: ITask) => void;
  onDelete: (id: string) => void;
}

const PRIORITY_STYLES: Record<TaskPriority, { label: string; classes: string }> = {
  high: {
    label: 'Yüksek',
    classes: 'bg-rose-50 text-rose-700 border-rose-200',
  },
  medium: {
    label: 'Orta',
    classes: 'bg-amber-50 text-amber-700 border-amber-200',
  },
  low: {
    label: 'Düşük',
    classes: 'bg-emerald-50 text-emerald-700 border-emerald-200',
  },
};

export function TaskItem({
  task,
  onToggleComplete,
  onEditClick,
  onDelete,
}: TaskItemProps) {
  const priorityStyle = PRIORITY_STYLES[task.priority];

  return (
    <article
      className={`group rounded-2xl border p-4 transition ${
        task.completed
          ? 'border-slate-200 bg-slate-50/80'
          : 'border-slate-200 bg-white shadow-xs hover:border-indigo-200'
      }`}
    >
      <div className="flex items-start gap-3.5">
        <button
          type="button"
          onClick={() => onToggleComplete(task.id)}
          aria-label={
            task.completed
              ? `${task.title} tamamlanmadı olarak işaretle`
              : `${task.title} tamamlandı olarak işaretle`
          }
          className={`mt-0.5 flex h-5 w-5 shrink-0 items-center justify-center rounded-md border transition ${
            task.completed
              ? 'border-indigo-600 bg-indigo-600 text-white'
              : 'border-slate-300 bg-white hover:border-indigo-500'
          }`}
        >
          {task.completed && <Check className="h-3.5 w-3.5 stroke-[3]" />}
        </button>

        <div className="min-w-0 flex-1">
          <div className="flex flex-wrap items-center gap-2">
            <h3
              className={`text-sm font-bold ${
                task.completed
                  ? 'text-slate-400 line-through'
                  : 'text-slate-900'
              }`}
            >
              {task.title}
            </h3>
            <span className="rounded-md bg-indigo-50 px-2 py-0.5 text-[11px] font-semibold text-indigo-700">
              {task.category}
            </span>
            <span
              className={`rounded-md border px-2 py-0.5 text-[11px] font-semibold ${priorityStyle.classes}`}
            >
              {priorityStyle.label}
            </span>
          </div>

          {task.description && (
            <p
              className={`mt-1.5 text-xs leading-relaxed ${
                task.completed ? 'text-slate-400' : 'text-slate-600'
              }`}
            >
              {task.description}
            </p>
          )}

          <div className="mt-2.5 flex items-center gap-3 text-[11px] text-slate-500">
            <span className="inline-flex items-center gap-1">
              <Calendar className="h-3.5 w-3.5" />
              <span>Hedef: {task.dueDate || 'Belirtilmedi'}</span>
            </span>
          </div>
        </div>

        <div className="flex shrink-0 items-center gap-1">
          <button
            type="button"
            onClick={() => onEditClick(task)}
            title="Güncelle"
            aria-label={`${task.title} görevini güncelle`}
            className="rounded-lg p-2 text-slate-500 transition hover:bg-indigo-50 hover:text-indigo-600"
          >
            <Pencil className="h-4 w-4" />
          </button>
          <button
            type="button"
            onClick={() => onDelete(task.id)}
            title="Sil"
            aria-label={`${task.title} görevini sil`}
            className="rounded-lg p-2 text-slate-500 transition hover:bg-rose-50 hover:text-rose-600"
          >
            <Trash2 className="h-4 w-4" />
          </button>
        </div>
      </div>
    </article>
  );
}
