import React from 'react';
import { TabId } from '../types';

interface BottomNavProps {
  activeTab: TabId;
  onSelectTab: (tab: TabId) => void;
}

export const BottomNav: React.FC<BottomNavProps> = ({ activeTab, onSelectTab }) => {
  const effectiveTab = activeTab === 'connectors' ? 'settings' : activeTab;

  const items: Array<{ id: 'assistant' | 'history' | 'settings'; label: string; icon: string }> = [
    { id: 'assistant', label: 'Assistant', icon: 'auto_awesome' },
    { id: 'history', label: 'History', icon: 'history' },
    { id: 'settings', label: 'Settings', icon: 'settings' },
  ];

  return (
    <nav
      aria-label="Primary navigation"
      className="fixed bottom-0 left-0 right-0 lg:static lg:w-full max-w-sm mx-auto bg-light-surface/95 dark:bg-dark-surface-container-low/95 backdrop-blur-md border-t border-light-outline-variant/60 dark:border-dark-outline-variant/60 px-4 py-2 z-20"
    >
      <div className="grid grid-cols-3 gap-2">
        {items.map((item) => {
          const isActive = effectiveTab === item.id;
          return (
            <button
              key={item.id}
              type="button"
              onClick={() => onSelectTab(item.id)}
              aria-current={isActive ? 'page' : undefined}
              className={`flex flex-col items-center justify-center min-h-12 rounded-xl gap-0.5 transition-colors duration-state-change focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accent-start ${
                isActive
                  ? 'text-light-primary dark:text-dark-primary'
                  : 'text-light-on-surface-variant dark:text-dark-on-surface-variant hover:text-light-on-surface dark:hover:text-dark-on-surface'
              }`}
            >
              <span
                className={`px-4 py-0.5 rounded-full flex items-center justify-center transition-colors duration-state-change ${
                  isActive ? 'bg-light-primary-container dark:bg-dark-primary-container' : ''
                }`}
              >
                <span
                  className="material-symbols-rounded text-[20px]"
                  style={isActive ? { fontVariationSettings: "'FILL' 1" } : undefined}
                  aria-hidden="true"
                >
                  {item.icon}
                </span>
              </span>
              <span className="font-label text-label-sm whitespace-nowrap">{item.label}</span>
            </button>
          );
        })}
      </div>
    </nav>
  );
};
