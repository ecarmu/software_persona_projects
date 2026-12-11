import { CheckSquare, RotateCcw } from 'lucide-react';

interface NavbarProps {
  totalCount: number;
  completedCount: number;
  onResetDemo: () => void;
}

export function Navbar({ totalCount, completedCount, onResetDemo }: NavbarProps) {
  return (
    <header className="sticky top-0 z-20 border-b border-slate-200 bg-white/90 backdrop-blur">
      <div className="mx-auto flex max-w-5xl items-center justify-between px-4 py-3.5 sm:px-6">
        <div className="flex items-center gap-3">
          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-indigo-600 text-white shadow-sm">
            <CheckSquare className="h-5 w-5" />
          </div>
          <div>
            <h1 className="text-lg font-bold tracking-tight text-slate-900">
              TaskFlow
            </h1>
            <p className="text-xs text-slate-500">
              React + TypeScript + LocalStorage Görev Yöneticisi
            </p>
          </div>
        </div>

        <div className="flex items-center gap-3">
          <span className="hidden rounded-full bg-indigo-50 px-3 py-1 text-xs font-semibold text-indigo-700 sm:inline-flex">
            {completedCount} / {totalCount} Tamamlandı
          </span>
          <button
            type="button"
            onClick={onResetDemo}
            title="Örnek görevleri sıfırla"
            className="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-medium text-slate-700 transition hover:bg-slate-50"
          >
            <RotateCcw className="h-3.5 w-3.5" />
            <span>Demo Verisi</span>
          </button>
        </div>
      </div>
    </header>
  );
}
