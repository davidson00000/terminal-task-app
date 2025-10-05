import React from 'react';
import type { Task } from '../types';

interface TaskListProps {
  tasks: Task[];
}

const TaskList: React.FC<TaskListProps> = ({ tasks }) => {
  if (tasks.length === 0) {
    return <p>No tasks found.</p>;
  }

  return (
    <ul className="font-mono">
      <li className="flex mb-1">
          <span className="w-12 font-bold text-[var(--secondary)]">ID</span>
          <span className="flex-1 font-bold text-[var(--secondary)]">Task</span>
          <span className="w-32 font-bold text-[var(--secondary)]">Due Date</span>
      </li>
      {tasks.map((task) => (
        <li key={task.id} className="flex">
          <span className="w-12 text-[var(--primary)]">{task.id}</span>
          <span className="flex-1 pr-4 break-words">{task.text}</span>
          <span className="w-32 text-[var(--secondary)]">{task.dueDate || '---'}</span>
        </li>
      ))}
    </ul>
  );
};

export default TaskList;