import { useState, type FormEvent } from 'react';
import { PlusCircle } from 'lucide-react';
import type {
  ITaskFormInput,
  TaskCategory,
  TaskPriority,
} from '../Interfaces/ITask';

interface TaskFormProps {
  onAddTask: (input: ITaskFormInput) => void;
}

const CATEGORIES: TaskCategory[] = ['İş', 'Eğitim', 'Kişisel', 'Alışveriş'];

export function TaskForm({ onAddTask }: TaskFormProps) {
  const [title, setTitle] = useState('');
  const [description, setDescription] = useState('');
  const [category, setCategory] = useState<TaskCategory>('Eğitim');
  const [priority, setPriority] = useState<TaskPriority>('medium');
  const [dueDate, setDueDate] = useState(() => {
    const d = new Date();
    d.setDate(d.getDate() + 2);
    return d.toISOString().split('T')[0];
  });
  const [error, setError] = useState('');

  const handleSubmit = (e: FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    const trimmedTitle = title.trim();
    if (!trimmedTitle) {
      setError('Lütfen bir görev başlığı girin.');
      return;
    }

    onAddTask({
      title: trimmedTitle,
      description: description.trim(),
      category,
      priority,
      dueDate,
    });

    setTitle('');
    setDescription('');
    setError('');
  };

  return (
    <form
      onSubmit={handleSubmit}
      className="rounded-2xl border border-slate-200 bg-white p-5 shadow-xs"
    >
      <div className="mb-4 flex items-center gap-2">
        <PlusCircle className="h-5 w-5 text-indigo-600" />
        <h2 className="text-base font-bold text-slate-900">Yeni Görev Ekle</h2>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
        <div className="sm:col-span-2">
          <label
            htmlFor="task-title"
            className="mb-1 block text-xs font-semibold text-slate-700"
          >
            Görev Başlığı *
          </label>
          <input
            id="task-title"
            type="text"
            value={title}
            onChange={(e) => {
              setTitle(e.target.value);
              if (error) setError('');
            }}
            placeholder="Örn: React bileşenlerini Netlify'da yayınla"
            className="w-full rounded-xl border border-slate-200 bg-slate-50 px-3.5 py-2.5 text-sm text-slate-900 placeholder:text-slate-400 focus:border-indigo-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-indigo-100"
          />
          {error && (
            <p className="mt-1 text-xs font-medium text-rose-600">{error}</p>
          )}
        </div>

        <div className="sm:col-span-2">
          <label
            htmlFor="task-desc"
            className="mb-1 block text-xs font-semibold text-slate-700"
          >
            Açıklama
          </label>
          <textarea
            id="task-desc"
            rows={2}
            value={description}
            onChange={(e) => setDescription(e.target.value)}
            placeholder="Görev ile ilgili kısa not veya detay ekleyin..."
            className="w-full resize-none rounded-xl border border-slate-200 bg-slate-50 px-3.5 py-2 text-sm text-slate-900 placeholder:text-slate-400 focus:border-indigo-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-indigo-100"
          />
        </div>

        <div>
          <label
            htmlFor="task-category"
            className="mb-1 block text-xs font-semibold text-slate-700"
          >
            Kategori
          </label>
          <select
            id="task-category"
            value={category}
            onChange={(e) => setCategory(e.target.value as TaskCategory)}
            className="w-full rounded-xl border border-slate-200 bg-slate-50 px-3 py-2.5 text-sm text-slate-900 focus:border-indigo-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-indigo-100"
          >
            {CATEGORIES.map((cat) => (
              <option key={cat} value={cat}>
                {cat}
              </option>
            ))}
          </select>
        </div>

        <div>
          <label
            htmlFor="task-priority"
            className="mb-1 block text-xs font-semibold text-slate-700"
          >
            Öncelik
          </label>
          <select
            id="task-priority"
            value={priority}
            onChange={(e) => setPriority(e.target.value as TaskPriority)}
            className="w-full rounded-xl border border-slate-200 bg-slate-50 px-3 py-2.5 text-sm text-slate-900 focus:border-indigo-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-indigo-100"
          >
            <option value="low">Düşük</option>
            <option value="medium">Orta</option>
            <option value="high">Yüksek</option>
          </select>
        </div>

        <div className="sm:col-span-2">
          <label
            htmlFor="task-date"
            className="mb-1 block text-xs font-semibold text-slate-700"
          >
            Hedef Tarih
          </label>
          <input
            id="task-date"
            type="date"
            value={dueDate}
            onChange={(e) => setDueDate(e.target.value)}
            className="w-full rounded-xl border border-slate-200 bg-slate-50 px-3.5 py-2.5 text-sm text-slate-900 focus:border-indigo-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-indigo-100"
          />
        </div>
      </div>

      <div className="mt-4 flex justify-end">
        <button
          type="submit"
          className="inline-flex items-center gap-2 rounded-xl bg-indigo-600 px-5 py-2.5 text-sm font-semibold text-white shadow-xs transition hover:bg-indigo-700 active:scale-[0.99]"
        >
          <PlusCircle className="h-4 w-4" />
          <span>Görev Ekle</span>
        </button>
      </div>
    </form>
  );
}
