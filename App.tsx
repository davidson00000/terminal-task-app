import React, { useState, useRef, useEffect, useCallback } from 'react';
import type { Task, Theme, HistoryItem } from './types';
import { THEMES, WELCOME_MESSAGE } from './constants';
import Help from './components/Help';
import TaskList from './components/TaskList';
import Info from './components/Info';
import CommandBar from './components/CommandBar';

const COMMANDS = ['help', 'info', 'ls', 'list', 'add', 'rm', 'search', 'theme list', 'theme set', 'clear', 'sudo', 'init', 'exit'];

const generateUniqueId = (existingTasks: Task[]): number => {
  const existingIds = new Set(existingTasks.map(t => t.id));
  let newId: number;
  do {
    newId = Math.floor(1000 + Math.random() * 9000);
  } while (existingIds.has(newId));
  return newId;
};


const App: React.FC = () => {
  const [appMode, setAppMode] = useState<'outer' | 'inner'>('outer');

  // --- Inner Shell State ---
  const [tasks, setTasks] = useState<Task[]>([]);
  const [theme, setTheme] = useState<Theme>(THEMES[0]);
  const [history, setHistory] = useState<HistoryItem[]>([{ command: '', output: WELCOME_MESSAGE }]);
  const [input, setInput] = useState<string>('');
  const [autoCompleteIndex, setAutoCompleteIndex] = useState(0);
  const [lastAutoCompleteInput, setLastAutoCompleteInput] = useState('');
  const inputRef = useRef<HTMLInputElement>(null);
  const terminalRef = useRef<HTMLDivElement>(null);

  // --- Outer Shell State ---
  const [outerInput, setOuterInput] = useState('');
  const [outerHistory, setOuterHistory] = useState<{ command: string; output: string }[]>([]);
  const outerInputRef = useRef<HTMLInputElement>(null);
  const outerTerminalRef = useRef<HTMLDivElement>(null);
  const [lastLoginTime] = useState(new Date().toString());


  // --- Effects ---
  useEffect(() => {
    if (appMode === 'inner') {
        inputRef.current?.focus();
    } else {
        outerInputRef.current?.focus();
    }
  }, [appMode]);

  useEffect(() => {
    if (appMode === 'inner' && terminalRef.current) {
      terminalRef.current.scrollTop = terminalRef.current.scrollHeight;
    }
  }, [history, appMode]);

  useEffect(() => {
    if (appMode === 'outer' && outerTerminalRef.current) {
        outerTerminalRef.current.scrollTop = outerTerminalRef.current.scrollHeight;
    }
  }, [outerHistory, appMode]);


  // --- Outer Shell Logic ---
  const processOuterCommand = (fullCommand: string): string => {
    const [command, ...args] = fullCommand.trim().split(/\s+/);
    const argString = args.join(' ');

    if (!command) {
      return '';
    }

    switch (command.toLowerCase()) {
      case 'help':
        const commands = {
          'help': 'Shows this help message.',
          'ls': 'Lists directory contents.',
          'pwd': 'Prints name of current/working directory.',
          'whoami': 'Prints effective user ID.',
          'date': 'Displays the current date and time.',
          'echo [text]': 'Displays a line of text.',
          'clear': 'Clears the terminal screen.',
          'exiton': 'Launches the EXITON Task Shell.',
        };
        const helpText = Object.entries(commands)
          .map(([cmd, desc]) => `${cmd.padEnd(14, ' ')}${desc}`)
          .join('\n');
        return `EXITON Mock Shell - v0.1\nThese shell commands are simulated for effect.\n\n${helpText}`;

      case 'ls':
        return 'README.md   config.json   tasks.log';

      case 'pwd':
        return '/home/exiton_user';

      case 'whoami':
        return 'exiton_user';

      case 'date':
        return new Date().toString();

      case 'echo':
        return argString;

      default:
        return `shell: command not found: ${command}`;
    }
  };

  const handleOuterKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Enter') {
      e.preventDefault();
      const command = outerInput.trim();
      const lowerCommand = command.toLowerCase();

      if (lowerCommand === 'exiton') {
        setOuterHistory([]);
        setOuterInput('');
        setHistory([{ command: '', output: WELCOME_MESSAGE }]);
        setInput('');
        setAppMode('inner');
      } else if (lowerCommand === 'clear') {
        setOuterHistory([]);
      } else {
        const output = processOuterCommand(command);
        if (command) {
          setOuterHistory(prev => [...prev, { command, output }]);
        }
      }
      setOuterInput('');
    }
  };
  
  const handleOuterTerminalClick = () => {
    outerInputRef.current?.focus();
  };

  // --- Inner Shell Logic ---
  const resetAutoComplete = () => {
    setAutoCompleteIndex(0);
    setLastAutoCompleteInput('');
  };

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    setInput(e.target.value);
    resetAutoComplete();
  };
  
  const handleAutoComplete = (e: React.MouseEvent | React.KeyboardEvent) => {
    e.preventDefault();

    const currentInput = input;
    const flatCommands = THEMES.map(t => `theme set ${t.name}`).concat(COMMANDS.filter(c => c !== 'theme set'));
    const suggestions = flatCommands.filter(cmd => cmd.startsWith(currentInput));

    if (suggestions.length === 0) return;

    const isNewCycle = currentInput !== lastAutoCompleteInput;
    const cycleIndex = isNewCycle ? 0 : autoCompleteIndex;
    
    const nextSuggestion = suggestions[cycleIndex % suggestions.length];
    setInput(nextSuggestion);
    
    setAutoCompleteIndex(cycleIndex + 1);
    setLastAutoCompleteInput(currentInput);
  };


  const processCommand = useCallback((commandStr: string): React.ReactNode => {
    const [command, ...args] = commandStr.trim().split(/\s+/);
    const argString = args.join(' ');
    
    const fullCommand = commandStr.trim().toLowerCase();

    if (fullCommand.startsWith('theme set')) {
      const themeName = args.length > 1 ? args[1] : undefined;
      if (themeName) {
        const newTheme = THEMES.find(t => t.name === themeName);
        if (newTheme) {
            setTheme(newTheme);
            return `Theme set to '${themeName}'.`;
        }
        return `Error: Theme '${themeName}' not found.`;
      }
       return "Usage: theme set <name>";
    }

    if (fullCommand === 'theme list') {
        return (
            <div>
                <p>Available themes:</p>
                <ul className="list-disc list-inside">{THEMES.map(t => <li key={t.name}>{t.name}</li>)}</ul>
            </div>
        );
    }


    switch (command.toLowerCase()) {
      case 'help':
        return <Help />;
      
      case 'info':
        return <Info />;

      case 'ls':
      case 'list':
        return <TaskList tasks={tasks} />;

      case 'add':
        if (!argString) return "Error: 'add' command requires an argument. Usage: add <task> [-d <date>]";
        
        let text = argString;
        let dueDate: string | undefined = undefined;
        
        const dIndex = argString.indexOf(' -d ');

        if (dIndex !== -1) {
            text = argString.substring(0, dIndex).trim();
            dueDate = argString.substring(dIndex + 4).trim();
            if (!dueDate) {
              return "Error: The -d flag requires a date. Usage: add <task> -d <date>";
            }
            const dateRegex = /^\d{8}$/;
            if (!dateRegex.test(dueDate)) {
                return "Error: Date format is invalid. Please use 8 digits (YYYYMMDD).";
            }
        }

        if (!text) return "Error: Task description cannot be empty.";

        const newTask: Task = { id: generateUniqueId(tasks), text, dueDate };
        setTasks(prev => [...prev, newTask]);
        
        if (dueDate) {
          return `Task added: "${text}" with due date: ${dueDate}`;
        }
        return `Task added: "${text}"`;

      case 'delete':
      case 'rm':
        if (!argString) return "Error: 'rm' command requires an ID. Usage: rm <id>";
        
        const idToDelete = parseInt(argString, 10);
        if (!isNaN(idToDelete)) {
            const taskExists = tasks.some(t => t.id === idToDelete);
            if (taskExists) {
                setTasks(prev => prev.filter(task => task.id !== idToDelete));
                return `Task ${idToDelete} deleted.`;
            }
        }
        
        const matchingTasks = tasks.filter(t => t.id.toString().includes(argString));

        if (matchingTasks.length === 0) {
            return `Error: No task found with ID matching '${argString}'.`;
        }

        if (matchingTasks.length === 1) {
            const taskToDelete = matchingTasks[0];
            setTasks(prev => prev.filter(task => task.id !== taskToDelete.id));
            return `Task ${taskToDelete.id} deleted.`;
        }

        return (
            <div>
                <p>Multiple tasks found matching '{argString}'. Please provide a more specific ID.</p>
                <TaskList tasks={matchingTasks} />
            </div>
        );

      case 'search':
        if (!argString) return "Error: 'search' command requires a query. Usage: search <query>";
        const results = tasks.filter(t => t.text.toLowerCase().includes(argString.toLowerCase()));
        return <TaskList tasks={results} />;

      case 'theme':
         return "Usage: theme list | theme set <name>";

      case 'clear':
        setHistory([{ command: '', output: WELCOME_MESSAGE }]);
        return null;
      
      case 'init':
        setTasks([]);
        setHistory([{ command: '', output: WELCOME_MESSAGE }]);
        return 'System initialized. All tasks have been cleared.';

      case 'exit':
        setHistory([{ command: '', output: WELCOME_MESSAGE }]);
        setInput('');
        setAppMode('outer');
        return null;

      case 'sudo':
        return 'User is not in the sudoers file. This incident will be reported.';

      case '':
        return '';

      default:
        return `Command not found: ${command}. Type 'help' for a list of commands.`;
    }
  }, [tasks]);

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Enter') {
      e.preventDefault();
      const output = processCommand(input);
      if (output !== null) {
        setHistory(prev => [...prev, { command: input, output }]);
      }
      setInput('');
      resetAutoComplete();
    } else if (e.key === 'Tab') {
      handleAutoComplete(e);
    }
  };

  const handleTerminalClick = () => {
    inputRef.current?.focus();
  };

  const handleCommandButtonClick = (command: string, needsArgs: boolean) => {
    if (needsArgs) {
      setInput(`${command} `);
      inputRef.current?.focus();
    } else {
      const output = processCommand(command);
      if (output !== null) {
        setHistory(prev => [...prev, { command, output }]);
      }
      setInput('');
      resetAutoComplete();
      inputRef.current?.focus();
    }
  };

  // --- RENDER ---
  const OuterShellPrompt = () => (
    <div className="flex items-center">
        <span className="text-gray-300">exiton_user@exiton_shell</span>
        <span className="text-cyan-400 mx-1">~</span>
        <span className="text-gray-300 mr-2">%</span>
    </div>
   );


  if (appMode === 'outer') {
    return (
      <div
        className="bg-black text-gray-300 h-screen p-2 flex flex-col font-mono"
        onClick={handleOuterTerminalClick}
      >
        <div ref={outerTerminalRef} className="terminal-scrollbar flex-grow overflow-y-auto">
           <div>Last login: {lastLoginTime} on ttys000</div>
           <div className="mt-2 mb-2">Please input 'exiton' to launch the task shell.</div>

          {outerHistory.map((item, index) => (
            <div key={index} className="mb-1">
              <div className="flex items-center">
                <OuterShellPrompt />
                <p className="whitespace-pre-wrap break-all">{item.command}</p>
              </div>
              {item.output && <div className="whitespace-pre-wrap break-words">{item.output}</div>}
            </div>
          ))}
        </div>
        <div className="flex items-center mt-2 flex-shrink-0">
          <OuterShellPrompt />
          <input
            ref={outerInputRef}
            type="text"
            value={outerInput}
            onChange={(e) => setOuterInput(e.target.value)}
            onKeyDown={handleOuterKeyDown}
            className="bg-transparent border-none outline-none w-full caret-green-400"
            autoComplete="off"
            autoCapitalize="off"
            spellCheck="false"
          />
        </div>
      </div>
    );
  }

  const dynamicStyles = {
    '--background': theme.background,
    '--text': theme.text,
    '--primary': theme.primary,
    '--secondary': theme.secondary,
  } as React.CSSProperties;

  return (
    <div
      style={dynamicStyles}
      className="bg-[var(--background)] text-[var(--text)] h-screen p-2 flex flex-col"
      onClick={handleTerminalClick}
    >
      <div ref={terminalRef} className="terminal-scrollbar flex-grow overflow-y-auto">
        {history.map((item, index) => (
          <div key={index} className="mb-2">
            {item.command && (
              <div className="flex items-center">
                <span className="text-[var(--primary)] mr-2">&gt;</span>
                <p className="flex-1 whitespace-pre-wrap break-all">{item.command}</p>
              </div>
            )}
            <div className="whitespace-pre-wrap break-words">{item.output}</div>
          </div>
        ))}
      </div>

      <div className="flex items-center mt-2 flex-shrink-0">
        <span className="text-[var(--primary)] mr-2">&gt;</span>
        <input
          ref={inputRef}
          type="text"
          value={input}
          onChange={handleInputChange}
          onKeyDown={handleKeyDown}
          className="bg-transparent border-none outline-none w-full caret-[var(--primary)]"
          autoComplete="off"
          autoCapitalize="off"
          spellCheck="false"
        />
      </div>
      <CommandBar 
        onCommandClick={handleCommandButtonClick} 
        onAutoCompleteClick={handleAutoComplete}
      />
    </div>
  );
};

export default App;