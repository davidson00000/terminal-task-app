import React from 'react';

interface CommandButton {
  name: string;
  needsArgs: boolean;
}

const COMMAND_BUTTONS: CommandButton[] = [
  { name: 'ls', needsArgs: false },
  { name: 'add', needsArgs: true },
  { name: 'rm', needsArgs: true },
  { name: 'help', needsArgs: false },
  { name: 'clear', needsArgs: false },
  { name: 'exit', needsArgs: false },
];

interface CommandBarProps {
  onCommandClick: (command: string, needsArgs: boolean) => void;
  onAutoCompleteClick: (e: React.MouseEvent) => void;
}

const CommandBar: React.FC<CommandBarProps> = ({ onCommandClick, onAutoCompleteClick }) => {
  return (
    <div className="flex items-center flex-wrap gap-2 mt-2 flex-shrink-0">
      {COMMAND_BUTTONS.map(({ name, needsArgs }) => (
        <button
          key={name}
          onClick={() => onCommandClick(name, needsArgs)}
          className="bg-transparent border border-[var(--primary)] text-[var(--primary)] rounded px-3 py-1 text-sm font-mono hover:bg-[var(--primary)] hover:text-[var(--background)] transition-colors duration-200"
          aria-label={`Execute or pre-fill ${name} command`}
        >
          {name}
        </button>
      ))}
      <div className="flex-grow" />
      <button
          onClick={onAutoCompleteClick}
          className="bg-transparent border border-[var(--primary)] text-[var(--primary)] rounded px-3 py-1 text-sm font-mono hover:bg-[var(--primary)] hover:text-[var(--background)] transition-colors duration-200"
          aria-label="Autocomplete command"
        >
          [TAB]
      </button>
    </div>
  );
};

export default CommandBar;