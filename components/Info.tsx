import React from 'react';

const Info: React.FC = () => {
  const infoItems = [
    { label: 'App Name', value: 'EXITON Task Shell' },
    { label: 'Version', value: '1.0.0' },
    { label: 'Build Date', value: '2024-07-30' },
    { label: 'Developer', value: 'Gemini AI' },
    { label: 'How to use', value: "Type 'help' to see all available commands." },
  ];

  return (
    <div>
      <p className="mb-2 text-[var(--secondary)]">Application Information:</p>
      <ul className="font-mono">
        {infoItems.map(({ label, value }) => (
          <li key={label} className="grid grid-cols-[12rem_1fr] items-baseline">
            <span className="text-[var(--primary)] pr-4">{label}</span>
            <span>{value}</span>
          </li>
        ))}
      </ul>
    </div>
  );
};

export default Info;