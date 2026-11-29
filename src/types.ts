export type ThemeMode = 'dark' | 'light';

export type OrbState = 'idle' | 'listening' | 'speaking';

export type TabId = 'assistant' | 'history' | 'settings' | 'connectors';

export type PermissionKey = 'calendar' | 'todos' | 'phone' | 'expenses';

export type ConfirmPolicyKey = 'sendingMessages' | 'makingCalls' | 'deletingItems';

export type ConfirmPolicyValue = 'ask_first' | 'always_allow';

export type HistoryGroup = 'Today' | 'Yesterday' | 'Earlier';

export type CategoryIcon =
  | 'check_circle'
  | 'account_balance_wallet'
  | 'call'
  | 'calendar_today'
  | 'chat'
  | 'auto_awesome';

export interface HistoryEntry {
  id: string;
  command: string;
  reply: string;
  timestamp: string;
  group: HistoryGroup;
  icon: CategoryIcon;
}

export interface TodoItem {
  id: string;
  title: string;
  list: string;
  done: boolean;
}

export interface CalendarEvent {
  id: string;
  title: string;
  time: string;
  day: 'Today' | 'Tomorrow';
}

export interface ExpenseItem {
  id: string;
  amount: number;
  currency: string;
  note: string;
  day: string;
}

export interface ContactItem {
  id: string;
  name: string;
  phone: string;
}

export interface ConnectorItem {
  id: 'google-calendar' | 'notion';
  name: string;
  description: string;
  icon: string;
  connected: boolean;
  accountLabel?: string;
  accentBg: boolean;
}

export interface AssistantActionResponse {
  actionType:
    | 'add_todo'
    | 'complete_todo'
    | 'delete_todo'
    | 'add_expense'
    | 'list_events'
    | 'add_event'
    | 'place_call'
    | 'send_message'
    | 'general_reply'
    | 'permission_denied';
  reply: string;
  requiresConfirmation: boolean;
  blockedByPermission?: string;
  todoTitle?: string;
  todoList?: string;
  expenseAmount?: number;
  expenseNote?: string;
  eventTitle?: string;
  eventTime?: string;
  eventDay?: string;
  contactName?: string;
  messageBody?: string;
  categoryIcon: CategoryIcon;
}

export interface PendingConfirmation {
  command: string;
  action: AssistantActionResponse;
}
