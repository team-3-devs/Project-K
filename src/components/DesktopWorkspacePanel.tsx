import React from 'react';
import { APP_NAME } from '../data/initialState';
import {
  CalendarEvent,
  ContactItem,
  ExpenseItem,
  PermissionKey,
  ThemeMode,
  TodoItem,
} from '../types';

interface DesktopWorkspacePanelProps {
  theme: ThemeMode;
  onToggleTheme: () => void;
  onReplayOnboarding: () => void;
  isPaused: boolean;
  permissions: Record<PermissionKey, boolean>;
  todos: TodoItem[];
  events: CalendarEvent[];
  expenses: ExpenseItem[];
  contacts: ContactItem[];
  onToggleTodo: (id: string) => void;
  onQuickCommand: (command: string) => void;
  onOpenSettings: () => void;
}

export const DesktopWorkspacePanel: React.FC<DesktopWorkspacePanelProps> = ({
  theme,
  onToggleTheme,
  onReplayOnboarding,
  isPaused,
  permissions,
  todos,
  events,
  expenses,
  contacts,
  onToggleTodo,
  onQuickCommand,
  onOpenSettings,
}) => {
  const weeklyTotal = expenses.reduce((sum, item) => sum + item.amount, 0);
  const todayEvents = events.filter((e) => e.day === 'Today');
  const tomorrowEvents = events.filter((e) => e.day === 'Tomorrow');

  return (
    <aside
      aria-label="Connected workspace"
      className="hidden lg:flex flex-col gap-6 flex-1 min-w-0 py-8 pr-4"
    >
      {/* Clean top bar */}
      <header className="flex items-center justify-between gap-4 pb-2 border-b border-light-outline-variant/60 dark:border-dark-outline-variant/60">
        <div className="flex items-center gap-3">
          <div className="w-9 h-9 rounded-full bg-gradient-to-br from-accent-start to-accent-end flex items-center justify-center text-light-on-primary shadow-sm">
            <span className="material-symbols-rounded text-[18px]" aria-hidden="true">
              graphic_eq
            </span>
          </div>
          <div className="flex flex-col">
            <span className="font-display text-title-md text-light-on-surface dark:text-dark-on-surface whitespace-nowrap">
              {APP_NAME} Workspace
            </span>
            <span className="font-body text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant">
              {isPaused
                ? 'Paused · Voice and actions stopped'
                : 'Synced with your voice permissions'}
            </span>
          </div>
        </div>

        <div className="flex items-center gap-2 shrink-0">
          <button
            type="button"
            onClick={onReplayOnboarding}
            className="h-10 px-4 rounded-full bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant hover:text-light-on-surface dark:hover:text-dark-on-surface transition-colors whitespace-nowrap"
          >
            Welcome tour
          </button>
          <button
            type="button"
            onClick={onToggleTheme}
            aria-label={theme === 'dark' ? 'Switch to light mode' : 'Switch to dark mode'}
            className="inline-flex items-center gap-2 h-10 px-4 rounded-full bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 font-label text-label-sm text-light-on-surface dark:text-dark-on-surface hover:bg-light-surface-container dark:hover:bg-dark-surface-container-high transition-colors whitespace-nowrap"
          >
            <span className="material-symbols-rounded text-[18px]" aria-hidden="true">
              {theme === 'dark' ? 'light_mode' : 'dark_mode'}
            </span>
            <span>{theme === 'dark' ? 'Light' : 'Dark'}</span>
          </button>
        </div>
      </header>

      {/* Two-column cards grid */}
      <div className="grid grid-cols-2 gap-5 items-start">
        {/* To-Do List */}
        <section className="rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none p-5 flex flex-col gap-4">
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-2.5">
              <div className="w-9 h-9 rounded-md bg-light-primary-container dark:bg-dark-primary-container flex items-center justify-center text-light-primary dark:text-dark-primary">
                <span className="material-symbols-rounded text-[20px]" aria-hidden="true">
                  check_circle
                </span>
              </div>
              <h2 className="font-headline text-headline-md text-light-on-surface dark:text-dark-on-surface">
                To-do list
              </h2>
            </div>
            <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant tabular-nums">
              {todos.filter((t) => !t.done).length} open
            </span>
          </div>

          {!permissions.todos ? (
            <div className="py-4 flex flex-col gap-2">
              <p className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                To-do list access is turned off.
              </p>
              <button
                type="button"
                onClick={onOpenSettings}
                className="self-start font-label text-label-sm text-light-primary dark:text-dark-primary hover:underline"
              >
                Manage in Settings
              </button>
            </div>
          ) : (
            <ul className="divide-y divide-light-outline-variant/40 dark:divide-dark-outline-variant/40">
              {todos.map((todo) => (
                <li key={todo.id} className="py-2.5 first:pt-0 last:pb-0">
                  <button
                    type="button"
                    onClick={() => onToggleTodo(todo.id)}
                    className="w-full flex items-center justify-between gap-3 text-left group"
                  >
                    <div className="flex items-center gap-3 min-w-0">
                      <span
                        className={`material-symbols-rounded text-[20px] shrink-0 transition-colors ${
                          todo.done
                            ? 'text-success'
                            : 'text-light-on-surface-variant dark:text-dark-on-surface-variant group-hover:text-light-primary dark:group-hover:text-dark-primary'
                        }`}
                        style={todo.done ? { fontVariationSettings: "'FILL' 1" } : undefined}
                        aria-hidden="true"
                      >
                        {todo.done ? 'check_circle' : 'radio_button_unchecked'}
                      </span>
                      <span
                        className={`font-body text-body-md truncate ${
                          todo.done
                            ? 'line-through text-light-on-surface-variant dark:text-dark-on-surface-variant'
                            : 'text-light-on-surface dark:text-dark-on-surface'
                        }`}
                      >
                        {todo.title}
                      </span>
                    </div>
                    <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant shrink-0">
                      {todo.list}
                    </span>
                  </button>
                </li>
              ))}
            </ul>
          )}
        </section>

        {/* Calendar */}
        <section className="rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none p-5 flex flex-col gap-4">
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-2.5">
              <div className="w-9 h-9 rounded-md bg-light-primary-container dark:bg-dark-primary-container flex items-center justify-center text-light-primary dark:text-dark-primary">
                <span className="material-symbols-rounded text-[20px]" aria-hidden="true">
                  calendar_today
                </span>
              </div>
              <h2 className="font-headline text-headline-md text-light-on-surface dark:text-dark-on-surface">
                Calendar
              </h2>
            </div>
            <button
              type="button"
              onClick={() => onQuickCommand("What's on today?")}
              className="font-label text-label-sm text-light-primary dark:text-dark-primary hover:underline"
            >
              Ask Kora
            </button>
          </div>

          {!permissions.calendar ? (
            <div className="py-4 flex flex-col gap-2">
              <p className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                Calendar access is turned off.
              </p>
              <button
                type="button"
                onClick={onOpenSettings}
                className="self-start font-label text-label-sm text-light-primary dark:text-dark-primary hover:underline"
              >
                Manage in Settings
              </button>
            </div>
          ) : (
            <div className="flex flex-col gap-3">
              <div>
                <p className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant mb-1.5">
                  Today
                </p>
                <ul className="flex flex-col gap-2">
                  {todayEvents.map((ev) => (
                    <li
                      key={ev.id}
                      className="flex items-center justify-between gap-2 text-body-md text-light-on-surface dark:text-dark-on-surface"
                    >
                      <span className="truncate">{ev.title}</span>
                      <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant tabular-nums shrink-0">
                        {ev.time}
                      </span>
                    </li>
                  ))}
                </ul>
              </div>
              <div className="pt-2 border-t border-light-outline-variant/40 dark:border-dark-outline-variant/40">
                <p className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant mb-1.5">
                  Tomorrow
                </p>
                <ul className="flex flex-col gap-2">
                  {tomorrowEvents.map((ev) => (
                    <li
                      key={ev.id}
                      className="flex items-center justify-between gap-2 text-body-md text-light-on-surface dark:text-dark-on-surface"
                    >
                      <span className="truncate">{ev.title}</span>
                      <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant tabular-nums shrink-0">
                        {ev.time}
                      </span>
                    </li>
                  ))}
                </ul>
              </div>
            </div>
          )}
        </section>

        {/* Daily Expenses */}
        <section className="rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none p-5 flex flex-col gap-4">
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-2.5">
              <div className="w-9 h-9 rounded-md bg-light-primary-container dark:bg-dark-primary-container flex items-center justify-center text-light-primary dark:text-dark-primary">
                <span className="material-symbols-rounded text-[20px]" aria-hidden="true">
                  account_balance_wallet
                </span>
              </div>
              <h2 className="font-headline text-headline-md text-light-on-surface dark:text-dark-on-surface">
                Expenses
              </h2>
            </div>
            <span className="font-title text-title-md text-light-on-surface dark:text-dark-on-surface tabular-nums">
              ₹{weeklyTotal.toLocaleString('en-IN')}
            </span>
          </div>

          {!permissions.expenses ? (
            <div className="py-4 flex flex-col gap-2">
              <p className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                Expenses access is turned off.
              </p>
              <button
                type="button"
                onClick={onOpenSettings}
                className="self-start font-label text-label-sm text-light-primary dark:text-dark-primary hover:underline"
              >
                Manage in Settings
              </button>
            </div>
          ) : (
            <ul className="divide-y divide-light-outline-variant/40 dark:divide-dark-outline-variant/40">
              {expenses.slice(0, 4).map((exp) => (
                <li
                  key={exp.id}
                  className="py-2.5 first:pt-0 last:pb-0 flex items-center justify-between gap-2"
                >
                  <div className="flex flex-col min-w-0">
                    <span className="font-body text-body-md text-light-on-surface dark:text-dark-on-surface truncate">
                      {exp.note}
                    </span>
                    <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant">
                      {exp.day}
                    </span>
                  </div>
                  <span className="font-label text-label-lg text-light-on-surface dark:text-dark-on-surface tabular-nums shrink-0">
                    {exp.currency}
                    {exp.amount.toLocaleString('en-IN')}
                  </span>
                </li>
              ))}
            </ul>
          )}
        </section>

        {/* Contacts / Quick Call */}
        <section className="rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none p-5 flex flex-col gap-4">
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-2.5">
              <div
                className={`w-9 h-9 rounded-md flex items-center justify-center ${
                  permissions.phone
                    ? 'bg-light-primary-container dark:bg-dark-primary-container text-light-primary dark:text-dark-primary'
                    : 'bg-light-surface-container dark:bg-dark-surface-container-high text-light-on-surface-variant dark:text-dark-on-surface-variant'
                }`}
              >
                <span className="material-symbols-rounded text-[20px]" aria-hidden="true">
                  call
                </span>
              </div>
              <h2 className="font-headline text-headline-md text-light-on-surface dark:text-dark-on-surface">
                Phone
              </h2>
            </div>
            <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant">
              {permissions.phone ? 'Granted' : 'Needs access'}
            </span>
          </div>

          <ul className="divide-y divide-light-outline-variant/40 dark:divide-dark-outline-variant/40">
            {contacts.map((contact) => (
              <li
                key={contact.id}
                className="py-2.5 first:pt-0 last:pb-0 flex items-center justify-between gap-2"
              >
                <div className="flex flex-col min-w-0">
                  <span className="font-body text-body-md text-light-on-surface dark:text-dark-on-surface">
                    {contact.name}
                  </span>
                  <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant tabular-nums">
                    {contact.phone}
                  </span>
                </div>
                <button
                  type="button"
                  onClick={() => onQuickCommand(`Call ${contact.name}`)}
                  className="h-9 px-3.5 rounded-full bg-light-surface-container dark:bg-dark-surface-container-high text-light-on-surface dark:text-dark-on-surface font-label text-label-sm hover:bg-light-primary-container dark:hover:bg-dark-primary-container hover:text-light-primary dark:hover:text-dark-primary transition-colors whitespace-nowrap"
                >
                  Call
                </button>
              </li>
            ))}
          </ul>
        </section>
      </div>
    </aside>
  );
};
