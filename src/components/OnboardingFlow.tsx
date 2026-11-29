import React, { useState } from 'react';
import { APP_NAME } from '../data/initialState';
import { ThemeMode } from '../types';

interface OnboardingFlowProps {
  theme: ThemeMode;
  onToggleTheme: () => void;
  onComplete: (micGranted: boolean) => void;
}

const STEPS = [
  {
    id: 'just-say-it',
    title: 'Just say it',
    body: 'Speak naturally to manage your calendar, to-dos, calls, and daily expenses—or type whenever it’s quiet.',
    skipLabel: 'Skip',
    ctaLabel: 'Continue',
  },
  {
    id: 'stay-in-control',
    title: 'You stay in control',
    body: `Choose the exact apps ${APP_NAME} can reach, and decide when it should ask you first before taking action.`,
    skipLabel: 'Skip',
    ctaLabel: 'Continue',
  },
  {
    id: 'private-by-design',
    title: 'Private by design',
    body: 'Your voice commands stay yours, with a one-tap pause switch whenever you want complete quiet.',
    skipLabel: 'Skip',
    ctaLabel: 'Continue',
  },
  {
    id: 'microphone',
    title: 'Hear you clearly',
    body: `Allow microphone access so ${APP_NAME} can listen when you tap the orb. You can always type instead.`,
    skipLabel: 'Not now',
    ctaLabel: 'Allow microphone',
  },
] as const;

export const OnboardingFlow: React.FC<OnboardingFlowProps> = ({
  theme,
  onToggleTheme,
  onComplete,
}) => {
  const [step, setStep] = useState(0);
  const [micStatusMessage, setMicStatusMessage] = useState<string | null>(null);
  const [requestingMic, setRequestingMic] = useState(false);

  const current = STEPS[step];

  const handleContinue = async () => {
    if (step < STEPS.length - 1) {
      setStep((s) => s + 1);
      return;
    }

    setRequestingMic(true);
    setMicStatusMessage(null);
    try {
      if (navigator.mediaDevices && navigator.mediaDevices.getUserMedia) {
        const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
        stream.getTracks().forEach((track) => track.stop());
        onComplete(true);
      } else {
        onComplete(false);
      }
    } catch {
      setMicStatusMessage('Microphone access was blocked. You can still type or enable it later.');
      setTimeout(() => onComplete(false), 1200);
    } finally {
      setRequestingMic(false);
    }
  };

  return (
    <div className="min-h-screen w-full bg-light-surface dark:bg-dark-surface text-light-on-surface dark:text-dark-on-surface flex flex-col">
      <main className="min-h-screen w-full max-w-sm mx-auto px-6 py-8 flex flex-col justify-between">
        {/* Top bar: step indicator + theme toggle + subtle Skip */}
        <header className="flex items-center justify-between gap-2">
          <div className="flex items-center gap-2" aria-label={`Step ${step + 1} of ${STEPS.length}`}>
            {STEPS.map((s, idx) => (
              <button
                key={s.id}
                type="button"
                aria-label={`Go to step ${idx + 1}`}
                onClick={() => setStep(idx)}
                className={`h-1.5 rounded-full transition-all duration-state-change ${
                  idx === step
                    ? 'w-6 bg-gradient-to-r from-accent-start to-accent-end'
                    : 'w-1.5 bg-light-surface-container-highest dark:bg-dark-surface-container-highest'
                }`}
              />
            ))}
          </div>

          <div className="flex items-center gap-1">
            <button
              type="button"
              onClick={onToggleTheme}
              aria-label={theme === 'dark' ? 'Switch to light mode' : 'Switch to dark mode'}
              className="inline-flex items-center justify-center w-11 h-11 rounded-full text-light-on-surface-variant dark:text-dark-on-surface-variant hover:bg-light-surface-container dark:hover:bg-dark-surface-container transition-colors duration-state-change"
            >
              <span className="material-symbols-rounded text-[20px]" aria-hidden="true">
                {theme === 'dark' ? 'light_mode' : 'dark_mode'}
              </span>
            </button>
            <button
              type="button"
              onClick={() => onComplete(false)}
              className="inline-flex items-center justify-center h-12 px-4 rounded-full bg-transparent text-light-on-surface-variant dark:text-dark-on-surface-variant font-label text-label-lg hover:text-light-on-surface dark:hover:text-dark-on-surface transition-colors duration-state-change whitespace-nowrap"
            >
              <span>{current.skipLabel}</span>
            </button>
          </div>
        </header>

        {/* Center: Calm abstract illustration + headline + one sentence */}
        <section className="flex flex-col items-center text-center gap-8 my-auto py-8">
          <div className="w-56 h-56 rounded-full bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/40 dark:border-transparent flex items-center justify-center relative">
            {step === 0 && (
              <svg viewBox="0 0 200 200" className="w-44 h-44" fill="none" aria-hidden="true">
                <defs>
                  <linearGradient id="orbGrad1" x1="20%" y1="15%" x2="85%" y2="85%">
                    <stop offset="0%" stopColor="#4F46E5" />
                    <stop offset="100%" stopColor="#7C3AED" />
                  </linearGradient>
                </defs>
                <circle cx="100" cy="100" r="84" stroke="url(#orbGrad1)" strokeOpacity="0.18" strokeWidth="1.5" />
                <circle cx="100" cy="100" r="64" stroke="url(#orbGrad1)" strokeOpacity="0.32" strokeWidth="1.5" />
                <circle cx="100" cy="100" r="44" fill="url(#orbGrad1)" />
                <rect x="86" y="92" width="4" height="16" rx="2" fill="#FFFFFF" fillOpacity="0.9" />
                <rect x="94" y="84" width="4" height="32" rx="2" fill="#FFFFFF" />
                <rect x="102" y="88" width="4" height="24" rx="2" fill="#FFFFFF" />
                <rect x="110" y="94" width="4" height="12" rx="2" fill="#FFFFFF" fillOpacity="0.9" />
              </svg>
            )}

            {step === 1 && (
              <svg viewBox="0 0 200 200" className="w-44 h-44" fill="none" aria-hidden="true">
                <defs>
                  <linearGradient id="ctrlGrad" x1="0%" y1="0%" x2="100%" y2="0%">
                    <stop offset="0%" stopColor="#4F46E5" />
                    <stop offset="100%" stopColor="#7C3AED" />
                  </linearGradient>
                </defs>
                <rect x="44" y="54" width="112" height="36" rx="18" fill="url(#ctrlGrad)" />
                <circle cx="138" cy="72" r="12" fill="#FFFFFF" />
                <rect
                  x="44"
                  y="110"
                  width="112"
                  height="36"
                  rx="18"
                  fill={theme === 'dark' ? '#26262E' : '#E6E6EC'}
                />
                <circle
                  cx="62"
                  cy="128"
                  r="12"
                  fill={theme === 'dark' ? '#A1A1AA' : '#FFFFFF'}
                />
              </svg>
            )}

            {step === 2 && (
              <svg viewBox="0 0 200 200" className="w-44 h-44" fill="none" aria-hidden="true">
                <defs>
                  <linearGradient id="shieldGrad" x1="20%" y1="10%" x2="80%" y2="90%">
                    <stop offset="0%" stopColor="#4F46E5" />
                    <stop offset="100%" stopColor="#7C3AED" />
                  </linearGradient>
                </defs>
                <path
                  d="M100 38L152 60V102C152 134.5 129.8 162.4 100 170C70.2 162.4 48 134.5 48 102V60L100 38Z"
                  fill="url(#shieldGrad)"
                  fillOpacity="0.18"
                  stroke="url(#shieldGrad)"
                  strokeWidth="3"
                  strokeLinejoin="round"
                />
                <rect x="82" y="92" width="36" height="30" rx="8" fill="url(#shieldGrad)" />
                <path
                  d="M89 92V83C89 76.9 93.9 72 100 72C106.1 72 111 76.9 111 83V92"
                  stroke="url(#shieldGrad)"
                  strokeWidth="3.5"
                  strokeLinecap="round"
                />
                <circle cx="100" cy="107" r="3.5" fill="#FFFFFF" />
              </svg>
            )}

            {step === 3 && (
              <div className="w-28 h-28 rounded-full bg-gradient-to-br from-accent-start to-accent-end flex items-center justify-center text-light-on-primary shadow-xl shadow-accent-start/25">
                <span className="material-symbols-rounded text-[48px]" aria-hidden="true">
                  mic
                </span>
              </div>
            )}
          </div>

          <div className="flex flex-col gap-3 max-w-xs">
            <h1 className="font-display text-display-lg-mobile text-light-on-surface dark:text-dark-on-surface text-balance">
              {current.title}
            </h1>
            <p className="font-body text-body-lg text-light-on-surface-variant dark:text-dark-on-surface-variant text-pretty">
              {current.body}
            </p>
            {micStatusMessage && (
              <p className="font-body text-body-md text-warning pt-1">{micStatusMessage}</p>
            )}
          </div>
        </section>

        {/* Bottom: Pill-shaped Continue / Allow microphone button */}
        <footer className="pt-4">
          <button
            type="button"
            disabled={requestingMic}
            onClick={handleContinue}
            className="w-full inline-flex items-center justify-center gap-2 h-12 px-6 rounded-full bg-gradient-to-r from-accent-start to-accent-end text-light-on-primary font-label text-label-lg transition-transform duration-state-change ease-state-change active:scale-[0.98] disabled:opacity-70 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accent-start"
          >
            {step === 3 && (
              <span className="material-symbols-rounded text-[20px]" aria-hidden="true">
                mic
              </span>
            )}
            <span>{requestingMic ? 'Checking microphone...' : current.ctaLabel}</span>
          </button>
        </footer>
      </main>
    </div>
  );
};
