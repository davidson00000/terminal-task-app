import React from 'react';
import type { Theme } from './types';

export const THEMES: Theme[] = [
  {
    name: 'neon',
    background: '#0d0221',
    text: '#00f0ff',
    primary: '#ff00ff',
    secondary: '#fefefe',
  },
  {
    name: 'terminal',
    background: '#000000',
    text: '#00ff00',
    primary: '#33ff33',
    secondary: '#ffffff',
  },
  {
    name: 'ocean',
    background: '#002b36',
    text: '#839496',
    primary: '#268bd2',
    secondary: '#eee8d5',
  },
    {
    name: 'dusk',
    background: '#282a36',
    text: '#f8f8f2',
    primary: '#bd93f9',
    secondary: '#ff79c6',
  },
];

const AsciiArt = () => (
    <pre className="font-mono text-[var(--primary)]" style={{ lineHeight: '1' }}>
{`
░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░

  ███████╗ ██╗  ██╗ ██████╗ ████████╗  ██████╗  ███╗   ██╗
  ██╔════╝ ╚██╗██╔╝   ██║   ╚══██╔══╝ ██╔═══██╗ ████╗  ██║
  █████╗    ╚███╔╝    ██║      ██║    ██║   ██║ ██╔██╗ ██║
  ██╔══╝    ██╔██╗    ██║      ██║    ██║   ██║ ██║╚██╗██║
  ███████╗ ██╔╝ ██╗ ██████╗    ██║    ╚██████╔╝ ██║ ╚████║
  ╚══════╝ ╚═╝  ╚═╝ ╚═════╝    ╚═╝     ╚═════╝  ╚═╝  ╚═══╝

░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░
`}
    </pre>
);

export const WELCOME_MESSAGE: React.ReactNode = (
  <div>
    <AsciiArt />
    <p className="mt-4 text-[var(--secondary)]">$ make human.protocols</p>
    <p className="mt-2">Welcome to EXITON Task Shell. Type 'help' to see available commands.</p>
  </div>
);