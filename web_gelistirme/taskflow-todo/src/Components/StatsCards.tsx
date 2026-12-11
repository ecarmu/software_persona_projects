import { CheckCircle2, Clock, ListTodo } from 'lucide-react';

interface StatsCardsProps {
  totalCount: number;
  pendingCount: number;
  completedCount: number;
}

export function StatsCards({
  totalCount,
  pendingCount,
  completedCount,
}: StatsCardsProps) {
  const completionRate =
    totalCount === 0 ? 0 : Math.round((completedCount / totalCount) * 100);

  return (
    <section aria-label="Özet İstatistikler" className="grid grid-cols-1 gap-3 sm:grid-cols-3">
      <div className="flex items-center justify-between rounded-2xl border border-slate-200 bg-white p-4 shadow-xs">
        <div>
          <p className="text-xs font-medium text-slate-500">Toplam Görev</p>
          <p className="mt-1 text-2xl font-bold text-slate-900">{totalCount}</p>
        </div>
        <div className="rounded-xl bg-slate-100 p-2.5 text-slate-700">
          <ListTodo className="h-5 w-5" />
        </div>
      </div>

      <div className="flex items-center justify-between rounded-2xl border border-slate-200 bg-white p-4 shadow-xs">
        <div>
          <p className="text-xs font-medium text-slate-500">Bekleyen</p>
          <p className="mt-1 text-2xl font-bold text-amber-600">{pendingCount}</p>
        </div>
        <div className="rounded-xl bg-amber-50 p-2.5 text-amber-600">
          <Clock className="h-5 w-5" />
        </div>
      </div>

      <div className="flex items-center justify-between rounded-2xl border border-slate-200 bg-white p-4 shadow-xs">
        <div>
          <p className="text-xs font-medium text-slate-500">
            Tamamlanan ({completionRate}%)
          </p>
          <p className="mt-1 text-2xl font-bold text-emerald-600">
            {completedCount}
          </p>
        </div>
        <div className="rounded-xl bg-emerald-50 p-2.5 text-emerald-600">
          <CheckCircle2 className="h-5 w-5" />
        </div>
      </div>
    </section>
  );
}
