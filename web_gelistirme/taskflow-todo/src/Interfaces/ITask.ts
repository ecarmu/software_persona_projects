export type TaskPriority = 'low' | 'medium' | 'high';

export type TaskCategory = 'İş' | 'Eğitim' | 'Kişisel' | 'Alışveriş';

export type TaskStatusFilter = 'all' | 'pending' | 'completed';

export interface ITask {
  id: string;
  title: string;
  description: string;
  category: TaskCategory;
  priority: TaskPriority;
  completed: boolean;
  dueDate: string;
  createdAt: string;
  updatedAt: string;
}

export interface ITaskFormInput {
  title: string;
  description: string;
  category: TaskCategory;
  priority: TaskPriority;
  dueDate: string;
}
