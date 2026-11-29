import { useEffect, useState } from 'react';
import { AssistantView } from './components/AssistantView';
import { BottomNav } from './components/BottomNav';
import { ConnectorsView } from './components/ConnectorsView';
import { DesktopWorkspacePanel } from './components/DesktopWorkspacePanel';
import { HistoryView } from './components/HistoryView';
import { OnboardingFlow } from './components/OnboardingFlow';
import { SettingsView } from './components/SettingsView';
import {
  INITIAL_ASK_BEFORE_DOING,
  INITIAL_CONNECTORS,
  INITIAL_CONTACTS,
  INITIAL_EVENTS,
  INITIAL_EXPENSES,
  INITIAL_HISTORY,
  INITIAL_PERMISSIONS,
  INITIAL_TODOS,
} from './data/initialState';
import {
  AssistantActionResponse,
  CalendarEvent,
  ConfirmPolicyKey,
  ConfirmPolicyValue,
  ConnectorItem,
  ExpenseItem,
  HistoryEntry,
  OrbState,
  PendingConfirmation,
  PermissionKey,
  TabId,
  ThemeMode,
  TodoItem,
} from './types';

function readStored<T>(key: string, fallback: T): T {
  try {
    const raw = localStorage.getItem(key);
    return raw ? (JSON.parse(raw) as T) : fallback;
  } catch {
    return fallback;
  }
}

export default function App() {
  const [theme, setTheme] = useState<ThemeMode>(() =>
    readStored<ThemeMode>('kora_theme', 'dark')
  );
  const [onboardingComplete, setOnboardingComplete] = useState<boolean>(() =>
    readStored<boolean>('kora_onboarding_done', false)
  );
  const [activeTab, setActiveTab] = useState<TabId>('assistant');

  // Assistant state (defaults to Listening Hero state as in Stitch 2._Home___Assistant__Dark___Hero_)
  const [orbState, setOrbState] = useState<OrbState>('listening');
  const [transcript, setTranscript] = useState<string>('"Add milk to my to-do list"');
  const [replyText, setReplyText] = useState<string>(
    'Added "Milk" to your Groceries to-do list.'
  );
  const [replyTimestamp, setReplyTimestamp] = useState<string>('Just now');
  const [showReplyCard, setShowReplyCard] = useState<boolean>(true);
  const [isProcessing, setIsProcessing] = useState<boolean>(false);
  const [errorMessage, setErrorMessage] = useState<string | null>(null);
  const [pendingConfirmation, setPendingConfirmation] =
    useState<PendingConfirmation | null>(null);
  const [blockedPermission, setBlockedPermission] = useState<string | null>(null);

  // Permissions, policies, connectors & workspace data
  const [isPaused, setIsPaused] = useState<boolean>(() =>
    readStored<boolean>('kora_paused', false)
  );
  const [permissions, setPermissions] = useState<Record<PermissionKey, boolean>>(() =>
    readStored('kora_permissions', INITIAL_PERMISSIONS)
  );
  const [askBeforeDoing, setAskBeforeDoing] = useState<
    Record<ConfirmPolicyKey, ConfirmPolicyValue>
  >(() => readStored('kora_ask_before', INITIAL_ASK_BEFORE_DOING));

  const [history, setHistory] = useState<HistoryEntry[]>(() =>
    readStored('kora_history', INITIAL_HISTORY)
  );
  const [todos, setTodos] = useState<TodoItem[]>(() =>
    readStored('kora_todos', INITIAL_TODOS)
  );
  const [events, setEvents] = useState<CalendarEvent[]>(() =>
    readStored('kora_events', INITIAL_EVENTS)
  );
  const [expenses, setExpenses] = useState<ExpenseItem[]>(() =>
    readStored('kora_expenses', INITIAL_EXPENSES)
  );
  const [connectors, setConnectors] = useState<ConnectorItem[]>(() =>
    readStored('kora_connectors', INITIAL_CONNECTORS)
  );

  // Sync dark class on <html>
  useEffect(() => {
    document.documentElement.classList.toggle('dark', theme === 'dark');
    try {
      localStorage.setItem('kora_theme', JSON.stringify(theme));
    } catch {
      // ignore storage errors
    }
  }, [theme]);

  useEffect(() => {
    try {
      localStorage.setItem('kora_onboarding_done', JSON.stringify(onboardingComplete));
      localStorage.setItem('kora_paused', JSON.stringify(isPaused));
      localStorage.setItem('kora_permissions', JSON.stringify(permissions));
      localStorage.setItem('kora_ask_before', JSON.stringify(askBeforeDoing));
      localStorage.setItem('kora_history', JSON.stringify(history));
      localStorage.setItem('kora_todos', JSON.stringify(todos));
      localStorage.setItem('kora_events', JSON.stringify(events));
      localStorage.setItem('kora_expenses', JSON.stringify(expenses));
      localStorage.setItem('kora_connectors', JSON.stringify(connectors));
    } catch {
      // ignore storage errors
    }
  }, [
    onboardingComplete,
    isPaused,
    permissions,
    askBeforeDoing,
    history,
    todos,
    events,
    expenses,
    connectors,
  ]);

  const handleToggleTheme = () => {
    setTheme((prev) => (prev === 'dark' ? 'light' : 'dark'));
  };

  const handleSetOrbStatePreview = (next: OrbState) => {
    setOrbState(next);
    setErrorMessage(null);
    setPendingConfirmation(null);
    setBlockedPermission(null);

    if (next === 'idle') {
      setTranscript('Tap the orb to speak');
      setShowReplyCard(false);
    } else if (next === 'listening') {
      setTranscript('"Add milk to my to-do list"');
      setReplyText('Added "Milk" to your Groceries to-do list.');
      setReplyTimestamp('Just now');
      setShowReplyCard(true);
    } else {
      const weeklyTotal = expenses.reduce((sum, e) => sum + e.amount, 0);
      setTranscript('"Spent ₹420 today"');
      setReplyText(
        `Logged ₹420 under today's expenses. Your weekly total is ₹${weeklyTotal.toLocaleString('en-IN')}.`
      );
      setReplyTimestamp('Just now');
      setShowReplyCard(true);
    }
  };

  const applyAssistantAction = (command: string, action: AssistantActionResponse) => {
    const nowTime = new Date().toLocaleTimeString([], {
      hour: 'numeric',
      minute: '2-digit',
    });

    if (action.actionType === 'add_todo' && action.todoTitle) {
      const newTodo: TodoItem = {
        id: `t-${Date.now()}`,
        title: action.todoTitle,
        list: action.todoList || 'Personal',
        done: false,
      };
      setTodos((prev) => [newTodo, ...prev]);
    } else if (action.actionType === 'complete_todo' && action.todoTitle) {
      const needle = action.todoTitle.toLowerCase();
      setTodos((prev) =>
        prev.map((t) =>
          t.title.toLowerCase().includes(needle) ? { ...t, done: true } : t
        )
      );
    } else if (action.actionType === 'delete_todo' && action.todoTitle) {
      const needle = action.todoTitle.toLowerCase();
      setTodos((prev) =>
        prev.filter((t) => !t.title.toLowerCase().includes(needle))
      );
    } else if (action.actionType === 'add_expense' && action.expenseAmount) {
      const newExp: ExpenseItem = {
        id: `ex-${Date.now()}`,
        amount: action.expenseAmount,
        currency: '₹',
        note: action.expenseNote || 'Daily expense',
        day: 'Today',
      };
      setExpenses((prev) => [newExp, ...prev]);
    } else if (action.actionType === 'add_event' && action.eventTitle) {
      const newEv: CalendarEvent = {
        id: `ev-${Date.now()}`,
        title: action.eventTitle,
        time: action.eventTime || '3:00 PM',
        day: action.eventDay === 'Tomorrow' ? 'Tomorrow' : 'Today',
      };
      setEvents((prev) => [...prev, newEv]);
    }

    const newEntry: HistoryEntry = {
      id: `h-${Date.now()}`,
      command,
      reply: action.reply,
      timestamp: nowTime,
      group: 'Today',
      icon: action.categoryIcon || 'auto_awesome',
    };
    setHistory((prev) => [newEntry, ...prev]);
  };

  const handleSubmitCommand = async (rawCommand: string) => {
    const command = rawCommand.trim();
    if (!command) return;

    setActiveTab('assistant');

    if (isPaused) {
      setShowReplyCard(true);
      setOrbState('idle');
      return;
    }

    setErrorMessage(null);
    setPendingConfirmation(null);
    setBlockedPermission(null);
    setTranscript(`"${command}"`);
    setOrbState('listening');
    setShowReplyCard(true);
    setIsProcessing(true);

    try {
      const weeklyExpenseTotal = expenses.reduce((sum, item) => sum + item.amount, 0);
      const res = await fetch('/api/assistant', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          command,
          permissions,
          askBeforeDoing,
          context: {
            todos,
            events,
            expenses,
            weeklyExpenseTotal,
            contacts: INITIAL_CONTACTS,
            currentTime: new Date().toLocaleString(),
          },
        }),
      });

      const data = await res.json();
      if (!res.ok) {
        throw new Error(data.error || 'Could not reach Kora assistant.');
      }

      const action = data as AssistantActionResponse;
      setOrbState('speaking');
      setReplyTimestamp('Just now');
      setReplyText(action.reply);

      if (action.actionType === 'permission_denied' && action.blockedByPermission) {
        setBlockedPermission(action.blockedByPermission);
        return;
      }

      if (action.requiresConfirmation) {
        setPendingConfirmation({ command, action });
        return;
      }

      applyAssistantAction(command, action);
    } catch (err: unknown) {
      const message =
        err instanceof Error ? err.message : 'Something went wrong reaching Kora.';
      setErrorMessage(message);
      setOrbState('idle');
    } finally {
      setIsProcessing(false);
    }
  };

  const handleConfirmPending = () => {
    if (!pendingConfirmation) return;
    const { command, action } = pendingConfirmation;
    let confirmedReply = action.reply;
    if (action.actionType === 'place_call') {
      confirmedReply = `Confirmed and placed call to ${action.contactName || 'contact'}.`;
    } else if (action.actionType === 'send_message') {
      confirmedReply = `Confirmed and sent message to ${action.contactName || 'contact'}.`;
    } else if (action.actionType === 'delete_todo') {
      confirmedReply = `Removed "${action.todoTitle || 'item'}" from your to-do list.`;
    }
    const finalizedAction: AssistantActionResponse = {
      ...action,
      requiresConfirmation: false,
      reply: confirmedReply,
    };
    setPendingConfirmation(null);
    setReplyText(confirmedReply);
    setReplyTimestamp('Just now');
    applyAssistantAction(command, finalizedAction);
  };

  const handleCancelPending = () => {
    setPendingConfirmation(null);
    setReplyText('Cancelled. Nothing was changed.');
    setReplyTimestamp('Just now');
    setOrbState('idle');
  };

  const handleTogglePermission = (key: PermissionKey) => {
    setPermissions((prev) => ({ ...prev, [key]: !prev[key] }));
  };

  const handleChangeConfirmPolicy = (
    key: ConfirmPolicyKey,
    value: ConfirmPolicyValue
  ) => {
    setAskBeforeDoing((prev) => ({ ...prev, [key]: value }));
  };

  const handleToggleConnector = (id: ConnectorItem['id']) => {
    setConnectors((prev) =>
      prev.map((c) => {
        if (c.id !== id) return c;
        const nextConnected = !c.connected;
        return {
          ...c,
          connected: nextConnected,
          accountLabel: nextConnected
            ? id === 'google-calendar'
              ? 'Connected · Primary calendar synced'
              : 'Connected · Personal workspace synced'
            : undefined,
        };
      })
    );
  };

  if (!onboardingComplete) {
    return (
      <OnboardingFlow
        theme={theme}
        onToggleTheme={handleToggleTheme}
        onComplete={() => setOnboardingComplete(true)}
      />
    );
  }

  const connectedCount = connectors.filter((c) => c.connected).length;

  return (
    <div className="min-h-screen w-full bg-light-background dark:bg-dark-surface text-light-on-surface dark:text-dark-on-surface">
      <div className="min-h-screen w-full max-w-6xl mx-auto lg:px-8 lg:flex lg:items-stretch lg:gap-10">
        {/* Primary Stitch Mobile Shell (full mobile screen on <lg; clean left column on lg+) */}
        <div className="min-h-screen lg:min-h-0 lg:my-6 lg:rounded-2xl lg:border lg:border-light-outline-variant/60 lg:dark:border-dark-outline-variant/60 lg:bg-light-background lg:dark:bg-dark-surface lg:overflow-hidden w-full max-w-sm mx-auto lg:mx-0 lg:shrink-0 flex flex-col justify-between relative">
          {activeTab === 'assistant' && (
            <AssistantView
              theme={theme}
              onToggleTheme={handleToggleTheme}
              orbState={orbState}
              onSetOrbState={handleSetOrbStatePreview}
              transcript={transcript}
              replyText={replyText}
              replyTimestamp={replyTimestamp}
              showReplyCard={showReplyCard}
              isProcessing={isProcessing}
              isPaused={isPaused}
              onResumeAssistant={() => setIsPaused(false)}
              errorMessage={errorMessage}
              pendingConfirmation={pendingConfirmation}
              blockedPermission={blockedPermission}
              onConfirmPending={handleConfirmPending}
              onCancelPending={handleCancelPending}
              onOpenSettings={() => setActiveTab('settings')}
              onSubmitCommand={handleSubmitCommand}
            />
          )}

          {activeTab === 'history' && (
            <HistoryView
              entries={history}
              onDeleteEntry={(id) =>
                setHistory((prev) => prev.filter((item) => item.id !== id))
              }
              onReplayCommand={handleSubmitCommand}
            />
          )}

          {activeTab === 'settings' && (
            <SettingsView
              theme={theme}
              onSetTheme={setTheme}
              isPaused={isPaused}
              onTogglePaused={() => setIsPaused((p) => !p)}
              permissions={permissions}
              onTogglePermission={handleTogglePermission}
              askBeforeDoing={askBeforeDoing}
              onChangeConfirmPolicy={handleChangeConfirmPolicy}
              connectedCount={connectedCount}
              onOpenConnectors={() => setActiveTab('connectors')}
              onReplayOnboarding={() => setOnboardingComplete(false)}
            />
          )}

          {activeTab === 'connectors' && (
            <ConnectorsView
              connectors={connectors}
              onToggleConnector={handleToggleConnector}
              onBack={() => setActiveTab('settings')}
            />
          )}

          {activeTab !== 'connectors' && (
            <BottomNav activeTab={activeTab} onSelectTab={setActiveTab} />
          )}
        </div>

        {/* Desktop Live Context Workspace (only visible on lg+ viewports) */}
        <DesktopWorkspacePanel
          theme={theme}
          onToggleTheme={handleToggleTheme}
          onReplayOnboarding={() => setOnboardingComplete(false)}
          isPaused={isPaused}
          permissions={permissions}
          todos={todos}
          events={events}
          expenses={expenses}
          contacts={INITIAL_CONTACTS}
          onToggleTodo={(id) =>
            setTodos((prev) =>
              prev.map((t) => (t.id === id ? { ...t, done: !t.done } : t))
            )
          }
          onQuickCommand={handleSubmitCommand}
          onOpenSettings={() => setActiveTab('settings')}
        />
      </div>
    </div>
  );
}
