import React, { useEffect, useRef, useState } from 'react';
import { APP_NAME } from '../data/initialState';
import { OrbState, PendingConfirmation, ThemeMode } from '../types';

interface AssistantViewProps {
  theme: ThemeMode;
  onToggleTheme: () => void;
  orbState: OrbState;
  onSetOrbState: (state: OrbState) => void;
  transcript: string;
  replyText: string;
  replyTimestamp: string;
  showReplyCard: boolean;
  isProcessing: boolean;
  isPaused: boolean;
  onResumeAssistant: () => void;
  errorMessage: string | null;
  pendingConfirmation: PendingConfirmation | null;
  blockedPermission: string | null;
  onConfirmPending: () => void;
  onCancelPending: () => void;
  onOpenSettings: () => void;
  onSubmitCommand: (command: string) => void;
}

interface SpeechRecognitionEventLike {
  results: {
    [index: number]: {
      isFinal: boolean;
      [index: number]: {
        transcript: string;
      };
    };
    length: number;
  };
}

interface SpeechRecognitionLike {
  continuous: boolean;
  interimResults: boolean;
  lang: string;
  onresult: ((event: SpeechRecognitionEventLike) => void) | null;
  onerror: (() => void) | null;
  onend: (() => void) | null;
  start: () => void;
  stop: () => void;
}

function getTimeGreeting(): string {
  const hour = new Date().getHours();
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

const SUGGESTION_CHIPS = [
  { label: "What's on today?", command: "What's on today?" },
  { label: 'Add a task', command: 'Add oat milk to my to-do list' },
  { label: 'Call someone', command: 'Call John' },
  { label: 'Log ₹420', command: 'Spent ₹420 today' },
];

export const AssistantView: React.FC<AssistantViewProps> = ({
  theme,
  onToggleTheme,
  orbState,
  onSetOrbState,
  transcript,
  replyText,
  replyTimestamp,
  showReplyCard,
  isProcessing,
  isPaused,
  onResumeAssistant,
  errorMessage,
  pendingConfirmation,
  blockedPermission,
  onConfirmPending,
  onCancelPending,
  onOpenSettings,
  onSubmitCommand,
}) => {
  const [inputValue, setInputValue] = useState('');
  const [liveSpeechText, setLiveSpeechText] = useState('');
  const [voiceListeningActive, setVoiceListeningActive] = useState(false);
  const [isSpeakingAloud, setIsSpeakingAloud] = useState(false);
  const recognitionRef = useRef<SpeechRecognitionLike | null>(null);

  useEffect(() => {
    return () => {
      if (recognitionRef.current) {
        try {
          recognitionRef.current.stop();
        } catch {
          // ignore cleanup errors
        }
      }
      if (typeof window !== 'undefined' && 'speechSynthesis' in window) {
        window.speechSynthesis.cancel();
      }
    };
  }, []);

  const handleStatePreviewClick = (nextState: OrbState) => {
    if (voiceListeningActive && recognitionRef.current) {
      try {
        recognitionRef.current.stop();
      } catch {
        // ignore
      }
      setVoiceListeningActive(false);
    }
    onSetOrbState(nextState);
  };

  const handleOrbTap = () => {
    if (isPaused) {
      onResumeAssistant();
      return;
    }

    if (voiceListeningActive) {
      if (recognitionRef.current) {
        try {
          recognitionRef.current.stop();
        } catch {
          // ignore
        }
      }
      setVoiceListeningActive(false);
      if (liveSpeechText.trim()) {
        const spoken = liveSpeechText.trim();
        setLiveSpeechText('');
        onSubmitCommand(spoken);
      } else {
        onSetOrbState('idle');
      }
      return;
    }

    const SpeechRecognitionCtor =
      (window as unknown as { SpeechRecognition?: new () => SpeechRecognitionLike }).SpeechRecognition ||
      (window as unknown as { webkitSpeechRecognition?: new () => SpeechRecognitionLike }).webkitSpeechRecognition;

    if (!SpeechRecognitionCtor) {
      // Fallback cycle when browser doesn't expose Web Speech API
      const order: OrbState[] = ['idle', 'listening', 'speaking'];
      const next = order[(order.indexOf(orbState) + 1) % order.length];
      onSetOrbState(next);
      return;
    }

    try {
      const recognition = new SpeechRecognitionCtor();
      recognition.continuous = false;
      recognition.interimResults = true;
      recognition.lang = 'en-US';
      recognitionRef.current = recognition;
      setLiveSpeechText('');
      setVoiceListeningActive(true);
      onSetOrbState('listening');

      let finalCaptured = '';

      recognition.onresult = (event) => {
        let interim = '';
        for (let i = 0; i < event.results.length; i += 1) {
          const res = event.results[i];
          const text = res[0]?.transcript || '';
          if (res.isFinal) {
            finalCaptured += text;
          } else {
            interim += text;
          }
        }
        setLiveSpeechText((finalCaptured || interim).trim());
      };

      recognition.onerror = () => {
        setVoiceListeningActive(false);
        onSetOrbState('idle');
      };

      recognition.onend = () => {
        setVoiceListeningActive(false);
        const spoken = finalCaptured.trim();
        if (spoken) {
          setLiveSpeechText('');
          onSubmitCommand(spoken);
        }
      };

      recognition.start();
    } catch {
      setVoiceListeningActive(false);
      const order: OrbState[] = ['idle', 'listening', 'speaking'];
      const next = order[(order.indexOf(orbState) + 1) % order.length];
      onSetOrbState(next);
    }
  };

  const handleSendForm = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = inputValue.trim();
    if (!trimmed || isProcessing) return;
    setInputValue('');
    onSubmitCommand(trimmed);
  };

  const handleSpeakReply = () => {
    if (typeof window === 'undefined' || !('speechSynthesis' in window) || !replyText) return;
    if (isSpeakingAloud) {
      window.speechSynthesis.cancel();
      setIsSpeakingAloud(false);
      return;
    }
    window.speechSynthesis.cancel();
    const utterance = new SpeechSynthesisUtterance(replyText);
    utterance.rate = 1.02;
    utterance.onstart = () => setIsSpeakingAloud(true);
    utterance.onend = () => setIsSpeakingAloud(false);
    utterance.onerror = () => setIsSpeakingAloud(false);
    window.speechSynthesis.speak(utterance);
  };

  const displayedTranscript = isPaused
    ? `${APP_NAME} is paused`
    : voiceListeningActive
      ? liveSpeechText
        ? `"${liveSpeechText}"`
        : 'Listening...'
      : transcript;

  return (
    <div className="flex-1 flex flex-col justify-between pb-24 lg:pb-6">
      {/* Top Header: Greeting + Interactive Orb State Switcher */}
      <header className="px-6 pt-8 pb-2 flex flex-col gap-3">
        <div className="flex items-center justify-between gap-2">
          <h1 className="font-display text-display-lg-mobile text-light-on-surface dark:text-dark-on-surface whitespace-nowrap">
            {getTimeGreeting()}
          </h1>
          <button
            type="button"
            onClick={onToggleTheme}
            aria-label={theme === 'dark' ? 'Switch to light mode' : 'Switch to dark mode'}
            className="lg:hidden inline-flex items-center justify-center w-11 h-11 rounded-full bg-light-surface-container dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 text-light-on-surface-variant dark:text-dark-on-surface-variant transition-colors duration-state-change"
          >
            <span className="material-symbols-rounded text-[20px]" aria-hidden="true">
              {theme === 'dark' ? 'light_mode' : 'dark_mode'}
            </span>
          </button>
        </div>

        <div
          className="self-start inline-flex items-center p-1 rounded-full bg-light-surface-container dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60"
          role="group"
          aria-label="Orb state preview"
        >
          {(['idle', 'listening', 'speaking'] as OrbState[]).map((stateKey) => {
            const active = orbState === stateKey;
            const label = stateKey.charAt(0).toUpperCase() + stateKey.slice(1);
            return (
              <button
                key={stateKey}
                type="button"
                onClick={() => handleStatePreviewClick(stateKey)}
                className={`px-3 py-1.5 rounded-full font-label text-label-sm transition-colors duration-state-change whitespace-nowrap ${
                  active
                    ? 'bg-light-surface dark:bg-dark-surface-container-high text-light-on-surface dark:text-dark-on-surface shadow-sm'
                    : 'text-light-on-surface-variant dark:text-dark-on-surface-variant hover:text-light-on-surface dark:hover:text-dark-on-surface'
                }`}
              >
                {label}
              </button>
            );
          })}
        </div>
      </header>

      {/* Center: Calm space with Live Transcript -> Voice Orb -> Assistant Reply Card */}
      <main className="flex-1 px-6 flex flex-col items-center justify-center gap-6 py-4">
        {/* Live Transcript above the orb */}
        <div className="min-h-12 flex items-center justify-center text-center px-4">
          <p
            className={`font-body text-body-lg text-pretty transition-colors duration-state-change ${
              orbState === 'idle' && !voiceListeningActive
                ? 'text-light-on-surface-variant dark:text-dark-on-surface-variant'
                : 'text-light-on-surface dark:text-dark-on-surface'
            }`}
          >
            {displayedTranscript}
          </p>
        </div>

        {/* Central Voice Orb */}
        <div className="relative flex items-center justify-center w-48 h-48">
          <span
            className={`absolute w-36 h-36 rounded-full bg-gradient-to-br from-accent-start/25 to-accent-end/25 blur-2xl transition-opacity duration-surface-enter ${
              isPaused ? 'opacity-20' : 'opacity-100'
            }`}
            aria-hidden="true"
          />
          <span
            className={`absolute inset-4 rounded-full border border-accent-start/35 transition-opacity duration-state-change ${
              orbState === 'idle' || isPaused
                ? 'opacity-25'
                : 'animate-ripple-1 opacity-100'
            }`}
            aria-hidden="true"
          />
          {orbState !== 'idle' && !isPaused && (
            <span
              className="absolute inset-1 rounded-full border border-accent-end/25 animate-ripple-2"
              aria-hidden="true"
            />
          )}

          <button
            type="button"
            onClick={handleOrbTap}
            aria-label={
              isPaused
                ? 'Assistant paused. Tap to resume.'
                : voiceListeningActive
                  ? 'Stop listening and send command'
                  : 'Tap to speak or switch orb state'
            }
            className={`relative w-28 h-28 rounded-full flex items-center justify-center ring-1 ring-white/20 shadow-xl transition-transform duration-state-change active:scale-95 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-accent-start ${
              isPaused
                ? 'bg-light-surface-container-highest dark:bg-dark-surface-container-highest text-light-on-surface-variant dark:text-dark-on-surface-variant shadow-none'
                : 'bg-gradient-to-br from-accent-start to-accent-end text-light-on-primary shadow-accent-start/25'
            }`}
          >
            {isPaused ? (
              <span className="material-symbols-rounded text-[36px]" aria-hidden="true">
                pause
              </span>
            ) : orbState === 'idle' ? (
              <span className="material-symbols-rounded text-[36px]" aria-hidden="true">
                mic
              </span>
            ) : orbState === 'listening' ? (
              <span className="flex items-center gap-1.5 h-8" aria-hidden="true">
                <span className="w-1 h-4 rounded-full bg-light-on-primary wave-bar" style={{ animationDelay: '0ms' }} />
                <span className="w-1 h-7 rounded-full bg-light-on-primary wave-bar" style={{ animationDelay: '150ms' }} />
                <span className="w-1 h-5 rounded-full bg-light-on-primary wave-bar" style={{ animationDelay: '300ms' }} />
                <span className="w-1 h-8 rounded-full bg-light-on-primary wave-bar" style={{ animationDelay: '450ms' }} />
                <span className="w-1 h-4 rounded-full bg-light-on-primary wave-bar" style={{ animationDelay: '600ms' }} />
              </span>
            ) : (
              <span className="material-symbols-rounded text-[36px]" aria-hidden="true">
                graphic_eq
              </span>
            )}
          </button>
        </div>

        {/* Assistant Reply Card below the orb */}
        <article
          aria-live="polite"
          className={`w-full rounded-xl bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none p-4 flex flex-col gap-3 transition-opacity duration-surface-enter ${
            showReplyCard || isPaused || errorMessage ? 'opacity-100' : 'opacity-0 pointer-events-none'
          }`}
        >
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-1.5">
              <span
                className={`material-symbols-rounded text-[16px] ${
                  errorMessage
                    ? 'text-light-error dark:text-dark-error'
                    : isPaused
                      ? 'text-warning'
                      : 'text-light-primary dark:text-dark-primary'
                }`}
                aria-hidden="true"
              >
                {errorMessage ? 'error' : isPaused ? 'pause_circle' : 'check_circle'}
              </span>
              <span className="font-label text-label-sm text-light-primary dark:text-dark-primary">
                {APP_NAME}
              </span>
            </div>

            <div className="flex items-center gap-2">
              {!isPaused && !errorMessage && replyText && (
                <button
                  type="button"
                  onClick={handleSpeakReply}
                  aria-label={isSpeakingAloud ? 'Stop speaking reply' : 'Read reply aloud'}
                  className="inline-flex items-center justify-center w-7 h-7 rounded-full text-light-on-surface-variant dark:text-dark-on-surface-variant hover:bg-light-surface-container dark:hover:bg-dark-surface-container-high transition-colors"
                >
                  <span className="material-symbols-rounded text-[16px]" aria-hidden="true">
                    {isSpeakingAloud ? 'volume_off' : 'volume_up'}
                  </span>
                </button>
              )}
              <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant tabular-nums">
                {isProcessing ? 'Thinking...' : replyTimestamp}
              </span>
            </div>
          </div>

          <p className="font-body text-body-md text-light-on-surface dark:text-dark-on-surface text-pretty">
            {errorMessage
              ? errorMessage
              : isPaused
                ? 'Listening and actions are currently paused in Settings.'
                : isProcessing
                  ? 'Processing your request...'
                  : replyText}
          </p>

          {isPaused && (
            <div className="flex justify-end">
              <button
                type="button"
                onClick={onResumeAssistant}
                className="h-9 px-4 rounded-full bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container font-label text-label-sm transition-colors"
              >
                Resume {APP_NAME}
              </button>
            </div>
          )}

          {!isPaused && pendingConfirmation && (
            <div className="flex items-center justify-end gap-2 pt-1">
              <button
                type="button"
                onClick={onCancelPending}
                className="h-9 px-4 rounded-full bg-light-surface-container dark:bg-dark-surface-container-high text-light-on-surface-variant dark:text-dark-on-surface-variant font-label text-label-sm transition-colors"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={onConfirmPending}
                className="h-9 px-4 rounded-full bg-gradient-to-r from-accent-start to-accent-end text-light-on-primary font-label text-label-sm transition-transform active:scale-95"
              >
                Confirm
              </button>
            </div>
          )}

          {!isPaused && blockedPermission && (
            <div className="flex justify-end pt-1">
              <button
                type="button"
                onClick={onOpenSettings}
                className="h-9 px-4 rounded-full bg-light-primary-container dark:bg-dark-primary-container text-light-on-primary-container dark:text-dark-on-primary-container font-label text-label-sm transition-colors"
              >
                Open Settings
              </button>
            </div>
          )}
        </article>
      </main>

      {/* Bottom Controls: Suggestion Chips + Type Instead Input */}
      <section className="px-6 pt-4 flex flex-col gap-3">
        <div className="flex items-center gap-2 overflow-x-auto pb-1 no-scrollbar">
          {SUGGESTION_CHIPS.map((chip) => (
            <button
              key={chip.label}
              type="button"
              disabled={isProcessing}
              onClick={() => onSubmitCommand(chip.command)}
              className="shrink-0 inline-flex items-center h-12 px-4 rounded-full bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 text-light-on-surface dark:text-dark-on-surface font-label text-label-lg shadow-sm dark:shadow-none hover:bg-light-surface-container dark:hover:bg-dark-surface-container-high transition-colors duration-state-change whitespace-nowrap disabled:opacity-60"
            >
              <span>{chip.label}</span>
            </button>
          ))}
        </div>

        <form
          onSubmit={handleSendForm}
          className="w-full flex items-center gap-2 min-h-12 pl-5 pr-2 py-1 rounded-full bg-light-surface-container-low dark:bg-dark-surface-container border border-light-outline-variant/60 dark:border-dark-outline-variant/60 shadow-sm dark:shadow-none focus-within:ring-2 focus-within:ring-accent-start/40"
        >
          <input
            type="text"
            value={inputValue}
            onChange={(e) => setInputValue(e.target.value)}
            placeholder={isPaused ? `${APP_NAME} is paused...` : 'Type instead...'}
            aria-label="Type a command instead of speaking"
            className="w-full bg-transparent border-none p-0 text-body-md text-light-on-surface dark:text-dark-on-surface placeholder:text-light-on-surface-variant dark:placeholder:text-dark-on-surface-variant focus:outline-none focus:ring-0"
          />
          <button
            type="submit"
            disabled={!inputValue.trim() || isProcessing}
            aria-label="Send message"
            className="w-10 h-10 shrink-0 rounded-full bg-light-surface-container-high dark:bg-dark-surface-container-high text-light-on-surface dark:text-dark-on-surface flex items-center justify-center transition-colors duration-state-change disabled:opacity-45 hover:bg-light-primary-container dark:hover:bg-dark-primary-container hover:text-light-primary dark:hover:text-dark-primary"
          >
            <span className="material-symbols-rounded text-[20px]" aria-hidden="true">
              arrow_upward
            </span>
          </button>
        </form>
      </section>
    </div>
  );
};
