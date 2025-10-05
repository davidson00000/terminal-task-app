export interface Task {
  id: number;
  text: string;
  dueDate?: string;
}

export interface Theme {
  name: string;
  background: string;
  text: string;
  primary: string;
  secondary: string;
}

export interface HistoryItem {
  command: string;
  output: React.ReactNode;
}