import {
  CalendarEvent,
  ConfirmPolicyKey,
  ConfirmPolicyValue,
  ConnectorItem,
  ContactItem,
  ExpenseItem,
  HistoryEntry,
  PermissionKey,
  TodoItem,
} from '../types';

export const APP_NAME = 'Kora';

export const INITIAL_PERMISSIONS: Record<PermissionKey, boolean> = {
  calendar: true,
  todos: true,
  phone: false,
  expenses: true,
};

export const INITIAL_ASK_BEFORE_DOING: Record<ConfirmPolicyKey, ConfirmPolicyValue> = {
  sendingMessages: 'ask_first',
  makingCalls: 'ask_first',
  deletingItems: 'ask_first',
};

export const INITIAL_HISTORY: HistoryEntry[] = [
  {
    id: 'h-1',
    command: 'Add milk to my to-do list',
    reply: 'Added "Milk" to Groceries.',
    timestamp: '6:14 PM',
    group: 'Today',
    icon: 'check_circle',
  },
  {
    id: 'h-2',
    command: 'Spent ₹420 today',
    reply: 'Logged ₹420 to daily expenses.',
    timestamp: '2:05 PM',
    group: 'Today',
    icon: 'account_balance_wallet',
  },
  {
    id: 'h-3',
    command: 'Call John',
    reply: 'Confirmed and placed call to John.',
    timestamp: '4:30 PM',
    group: 'Yesterday',
    icon: 'call',
  },
  {
    id: 'h-4',
    command: "What's on tomorrow?",
    reply: '2 meetings: Design sync (10 AM) and Dentist (4 PM).',
    timestamp: '9:15 AM',
    group: 'Yesterday',
    icon: 'calendar_today',
  },
];

export const INITIAL_TODOS: TodoItem[] = [
  { id: 't-1', title: 'Milk', list: 'Groceries', done: false },
  { id: 't-2', title: 'Sourdough bread', list: 'Groceries', done: true },
  { id: 't-3', title: 'Review Q4 budget notes', list: 'Personal', done: false },
];

export const INITIAL_EVENTS: CalendarEvent[] = [
  { id: 'e-1', title: 'Morning standup', time: '9:30 AM', day: 'Today' },
  { id: 'e-2', title: 'Product review with Maya', time: '2:00 PM', day: 'Today' },
  { id: 'e-3', title: 'Design sync', time: '10:00 AM', day: 'Tomorrow' },
  { id: 'e-4', title: 'Dentist', time: '4:00 PM', day: 'Tomorrow' },
];

export const INITIAL_EXPENSES: ExpenseItem[] = [
  { id: 'ex-1', amount: 420, currency: '₹', note: 'Daily expenses', day: 'Today' },
  { id: 'ex-2', amount: 1760, currency: '₹', note: 'Earlier this week', day: 'This week' },
];

export const INITIAL_CONTACTS: ContactItem[] = [
  { id: 'c-1', name: 'John', phone: '+91 98201 44210' },
  { id: 'c-2', name: 'Maya', phone: '+91 98114 20983' },
  { id: 'c-3', name: 'Arjun', phone: '+91 99002 77315' },
];

export const INITIAL_CONNECTORS: ConnectorItem[] = [
  {
    id: 'google-calendar',
    name: 'Google Calendar',
    description: 'Check your schedule and add new events by voice',
    icon: 'calendar_today',
    connected: false,
    accentBg: true,
  },
  {
    id: 'notion',
    name: 'Notion',
    description: 'Save quick voice notes and to-dos to your workspace',
    icon: 'description',
    connected: false,
    accentBg: false,
  },
];
