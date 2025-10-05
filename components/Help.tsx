import React from 'react';

const commands = [
  { cmd: 'help', desc: 'Shows this help message.' },
  { cmd: 'info', desc: 'Displays application information.' },
  { cmd: 'ls', desc: 'Lists all tasks.' },
  { cmd: 'add <task> [-d <date>]', desc: 'Adds a task. Use -d flag for an optional due date (YYYYMMDD).' },
  { cmd: 'rm <id>', desc: 'Deletes a task by ID. Lists matches for ambiguous partial IDs.' },
  { cmd: 'search <query>', desc: 'Searches for tasks containing the query.' },
  { cmd: 'theme list', desc: 'Lists available themes.' },
  { cmd: 'theme set <name>', desc: 'Sets the active theme.' },
  { cmd: 'clear', desc: 'Clears the command history from the screen.' },
  { cmd: 'init', desc: 'Deletes all tasks and resets the application.' },
  { cmd: 'exit', desc: 'Exits the task application.' },
];

const Help: React.FC = () => {
  return (
    <div>
      <p className="mb-2 text-[var(--secondary)]">Available commands:</p>
      <ul className="font-mono">
        {commands.map(({ cmd, desc }) => (
          <li key={cmd} className="grid grid-cols-[12rem_1fr] items-baseline">
            <span className="text-[var(--primary)] pr-4">{cmd}</span>
            <span>{desc}</span>
          </li>
        ))}
      </ul>
    </div>
  );
};

export default Help;