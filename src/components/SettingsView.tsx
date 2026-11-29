import React from 'react';
import {
  ConfirmPolicyKey,
  ConfirmPolicyValue,
  PermissionKey,
  ThemeMode,
} from '../types';

interface SettingsViewProps {
  theme: ThemeMode;
  onSetTheme: (theme: ThemeMode) => void;
  isPaused: boolean;
  onTogglePaused: () => void;
  permissions: Record<PermissionKey, boolean>;
  onTogglePermission: (key: PermissionKey) => void;
  askBeforeDoing: Record<ConfirmPolicyKey, ConfirmPolicyValue>;
  onChangeConfirmPolicy: (key: ConfirmPolicyKey, value: ConfirmPolicyValue) => void;
  connectedCount: number;
  onOpenConnectors: () => void;
  onReplayOnboarding: () => void;
}

const APP_ROWS: Array<{
  key: PermissionKey;
  label: string;
  subtitle: string;
  icon: string;
}> = [
  {
    key: 'calendar',
    label: 'Calendar',
    subtitle: 'View and add events',
    icon: 'calendar_today',
  },
  {
    key: 'todos',
    label: 'To-do list',
    subtitle: 'Add and check off tasks',
    icon: 'check_circle',
  },
  {
    key: 'phone',
    label: 'Phone',
    subtitle: 'Place calls to contacts',
    icon: 'call',
  },
  {
    key: 'expenses',
    label: 'Expenses',
    subtitle: 'Log daily spending',
    icon: 'account_balance_wallet',
  },
];

const POLICY_ROWS: Array<{ key: ConfirmPolicyKey; label: string }> = [
  { key: 'sendingMessages', label: 'Sending messages' },
  { key: 'makingCalls', label: 'Making calls' },
  { key: 'deletingItems', label: 'Deleting items' },
];

export const SettingsView: React.FC<SettingsViewProps> = ({
  theme,
  onSetTheme,
  isPaused,
  onTogglePaused,
  permissions,
  onTogglePermission,
  askBeforeDoing,
  onChangeConfirmPolicy,
  connectedCount,
  onOpenConnectors,
  onReplayOnboarding,
}) => {
  return (
    <div className="flex-1 flex flex-col pb-24 lg:pb-6">
      <header className="px-6 pt-8 pb-4">
        <h1 className="font-headline text-headline-lg text-light-on-surface dark:text-dark-on-surface">
          Settings
        </h1>
      </header>

      <main className="px-6 flex flex-col gap-6">
        {/* Prominent but unobtrusive "Pause assistant" kill switch */}
        <section aria-label="Assistant status">
          <div className="rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none p-4 flex items-center justify-between gap-4">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-full bg-light-surface-container dark:bg-dark-surface-container-high flex items-center justify-center text-light-on-surface dark:text-dark-on-surface">
                <span className="material-symbols-rounded text-[22px]" aria-hidden="true">
                  pause_circle
                </span>
              </div>
              <div className="flex flex-col">
                <span className="font-title text-title-md text-light-on-surface dark:text-dark-on-surface">
                  Pause assistant
                </span>
                <span className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                  Stop listening and all actions
                </span>
              </div>
            </div>
            <button
              type="button"
              role="switch"
              aria-checked={isPaused}
              aria-label="Pause assistant"
              onClick={onTogglePaused}
              className={`relative shrink-0 inline-flex items-center w-14 h-8 p-1 rounded-full transition-colors duration-state-change ease-state-change focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accent-start ${
                isPaused
                  ? 'bg-gradient-to-r from-accent-start to-accent-end shadow-inner'
                  : 'bg-light-surface-container-highest dark:bg-dark-surface-container-highest'
              }`}
            >
              <span
                className={`w-6 h-6 rounded-full shadow-sm transition-transform duration-state-change ease-state-change ${
                  isPaused
                    ? 'bg-light-surface translate-x-6'
                    : 'bg-light-surface dark:bg-dark-on-surface-variant translate-x-0'
                }`}
              />
            </button>
          </div>
        </section>

        {/* Section: Apps the assistant can use */}
        <section className="flex flex-col gap-3">
          <h2 className="font-headline text-headline-md text-light-on-surface dark:text-dark-on-surface">
            Apps the assistant can use
          </h2>
          <div className="rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none divide-y divide-light-outline-variant/40 dark:divide-dark-outline-variant/40">
            {APP_ROWS.map((row) => {
              const granted = permissions[row.key];
              return (
                <div
                  key={row.key}
                  className="p-4 flex items-center justify-between gap-3 min-h-16"
                >
                  <div className="flex items-center gap-3 min-w-0">
                    <div
                      className={`w-10 h-10 shrink-0 rounded-md flex items-center justify-center transition-colors duration-state-change ${
                        granted
                          ? 'bg-light-primary-container dark:bg-dark-primary-container text-light-primary dark:text-dark-primary'
                          : 'bg-light-surface-container dark:bg-dark-surface-container-high text-light-on-surface-variant dark:text-dark-on-surface-variant'
                      }`}
                    >
                      <span className="material-symbols-rounded text-[22px]" aria-hidden="true">
                        {row.icon}
                      </span>
                    </div>
                    <div className="flex flex-col min-w-0">
                      <div className="flex items-center gap-2 flex-wrap">
                        <span className="font-title text-title-md text-light-on-surface dark:text-dark-on-surface">
                          {row.label}
                        </span>
                        <span
                          className={`inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full font-label text-label-sm ${
                            granted
                              ? 'bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container'
                              : 'bg-light-surface-container dark:bg-dark-surface-container-high text-light-on-surface-variant dark:text-dark-on-surface-variant'
                          }`}
                        >
                          <span
                            className={`w-1.5 h-1.5 rounded-full ${
                              granted ? 'bg-success' : 'bg-warning'
                            }`}
                            aria-hidden="true"
                          />
                          {granted ? 'Granted' : 'Needs access'}
                        </span>
                      </div>
                      <span className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                        {row.subtitle}
                      </span>
                    </div>
                  </div>

                  <button
                    type="button"
                    role="switch"
                    aria-checked={granted}
                    aria-label={`${row.label} access`}
                    onClick={() => onTogglePermission(row.key)}
                    className={`relative shrink-0 inline-flex items-center w-14 h-8 p-1 rounded-full transition-colors duration-state-change ease-state-change focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accent-start ${
                      granted
                        ? 'bg-gradient-to-r from-accent-start to-accent-end shadow-inner'
                        : 'bg-light-surface-container-highest dark:bg-dark-surface-container-highest'
                    }`}
                  >
                    <span
                      className={`w-6 h-6 rounded-full shadow-sm transition-transform duration-state-change ease-state-change ${
                        granted
                          ? 'bg-light-surface translate-x-6'
                          : 'bg-light-surface dark:bg-dark-on-surface-variant translate-x-0'
                      }`}
                    />
                  </button>
                </div>
              );
            })}
          </div>
        </section>

        {/* Section: Ask before doing */}
        <section className="flex flex-col gap-3">
          <h2 className="font-headline text-headline-md text-light-on-surface dark:text-dark-on-surface">
            Ask before doing
          </h2>
          <div className="rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none divide-y divide-light-outline-variant/40 dark:divide-dark-outline-variant/40">
            {POLICY_ROWS.map((policy) => {
              const value = askBeforeDoing[policy.key];
              return (
                <div key={policy.key} className="p-4 flex flex-col gap-2.5">
                  <span className="font-title text-title-md text-light-on-surface dark:text-dark-on-surface">
                    {policy.label}
                  </span>
                  <div className="grid grid-cols-2 p-1 rounded-full bg-light-surface-container dark:bg-dark-surface-container-high">
                    <button
                      type="button"
                      onClick={() => onChangeConfirmPolicy(policy.key, 'ask_first')}
                      className={`h-10 px-3 rounded-full font-label text-label-sm whitespace-nowrap transition-colors duration-state-change ${
                        value === 'ask_first'
                          ? 'bg-light-surface dark:bg-dark-surface-container-highest text-light-on-surface dark:text-dark-on-surface shadow-sm'
                          : 'text-light-on-surface-variant dark:text-dark-on-surface-variant'
                      }`}
                    >
                      Ask first
                    </button>
                    <button
                      type="button"
                      onClick={() => onChangeConfirmPolicy(policy.key, 'always_allow')}
                      className={`h-10 px-3 rounded-full font-label text-label-sm whitespace-nowrap transition-colors duration-state-change ${
                        value === 'always_allow'
                          ? 'bg-light-surface dark:bg-dark-surface-container-highest text-light-on-surface dark:text-dark-on-surface shadow-sm'
                          : 'text-light-on-surface-variant dark:text-dark-on-surface-variant'
                      }`}
                    >
                      Always allow
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        </section>

        {/* Section: Connectors & Preferences */}
        <section className="flex flex-col gap-3">
          <h2 className="font-headline text-headline-md text-light-on-surface dark:text-dark-on-surface">
            Services & appearance
          </h2>
          <div className="rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none divide-y divide-light-outline-variant/40 dark:divide-dark-outline-variant/40">
            <button
              type="button"
              onClick={onOpenConnectors}
              className="w-full p-4 flex items-center justify-between gap-3 text-left hover:bg-light-surface-container/60 dark:hover:bg-dark-surface-container-high/50 transition-colors rounded-t-xl"
            >
              <div className="flex items-center gap-3 min-w-0">
                <div className="w-10 h-10 shrink-0 rounded-md bg-light-primary-container dark:bg-dark-primary-container flex items-center justify-center text-light-primary dark:text-dark-primary">
                  <span className="material-symbols-rounded text-[22px]" aria-hidden="true">
                    extension
                  </span>
                </div>
                <div className="flex flex-col min-w-0">
                  <span className="font-title text-title-md text-light-on-surface dark:text-dark-on-surface">
                    Connectors
                  </span>
                  <span className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                    {connectedCount > 0
                      ? `${connectedCount} service${connectedCount > 1 ? 's' : ''} linked`
                      : 'Link Google Calendar and Notion'}
                  </span>
                </div>
              </div>
              <span
                className="material-symbols-rounded text-[20px] text-light-on-surface-variant dark:text-dark-on-surface-variant"
                aria-hidden="true"
              >
                chevron_right
              </span>
            </button>

            <div className="p-4 flex flex-col gap-2.5">
              <span className="font-title text-title-md text-light-on-surface dark:text-dark-on-surface">
                Appearance
              </span>
              <div className="grid grid-cols-2 p-1 rounded-full bg-light-surface-container dark:bg-dark-surface-container-high">
                <button
                  type="button"
                  onClick={() => onSetTheme('light')}
                  className={`h-10 px-3 rounded-full font-label text-label-sm whitespace-nowrap transition-colors duration-state-change ${
                    theme === 'light'
                      ? 'bg-light-surface dark:bg-dark-surface-container-highest text-light-on-surface dark:text-dark-on-surface shadow-sm'
                      : 'text-light-on-surface-variant dark:text-dark-on-surface-variant'
                  }`}
                >
                  Light
                </button>
                <button
                  type="button"
                  onClick={() => onSetTheme('dark')}
                  className={`h-10 px-3 rounded-full font-label text-label-sm whitespace-nowrap transition-colors duration-state-change ${
                    theme === 'dark'
                      ? 'bg-light-surface dark:bg-dark-surface-container-highest text-light-on-surface dark:text-dark-on-surface shadow-sm'
                      : 'text-light-on-surface-variant dark:text-dark-on-surface-variant'
                  }`}
                >
                  Dark
                </button>
              </div>
            </div>

            <button
              type="button"
              onClick={onReplayOnboarding}
              className="w-full p-4 flex items-center justify-between gap-3 text-left hover:bg-light-surface-container/60 dark:hover:bg-dark-surface-container-high/50 transition-colors rounded-b-xl"
            >
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 shrink-0 rounded-md bg-light-surface-container dark:bg-dark-surface-container-high flex items-center justify-center text-light-on-surface-variant dark:text-dark-on-surface-variant">
                  <span className="material-symbols-rounded text-[20px]" aria-hidden="true">
                    replay
                  </span>
                </div>
                <div className="flex flex-col">
                  <span className="font-title text-title-md text-light-on-surface dark:text-dark-on-surface">
                    Replay welcome tour
                  </span>
                  <span className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                    Review privacy & microphone setup
                  </span>
                </div>
              </div>
              <span
                className="material-symbols-rounded text-[20px] text-light-on-surface-variant dark:text-dark-on-surface-variant"
                aria-hidden="true"
              >
                chevron_right
              </span>
            </button>
          </div>
        </section>
      </main>
    </div>
  );
};
