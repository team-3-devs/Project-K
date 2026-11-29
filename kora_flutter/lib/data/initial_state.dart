import '../models/kora_models.dart';

const String kAppName = 'Kora';

const Map<PermissionKey, bool> kInitialPermissions = {
  PermissionKey.calendar: true,
  PermissionKey.todos: true,
  PermissionKey.phone: false,
  PermissionKey.expenses: true,
};

const Map<ConfirmPolicyKey, ConfirmPolicyValue> kInitialAskBeforeDoing = {
  ConfirmPolicyKey.sendingMessages: ConfirmPolicyValue.askFirst,
  ConfirmPolicyKey.makingCalls: ConfirmPolicyValue.askFirst,
  ConfirmPolicyKey.deletingItems: ConfirmPolicyValue.askFirst,
};

const List<HistoryEntry> kInitialHistory = [
  HistoryEntry(
    id: 'h-1',
    command: 'Add milk to my to-do list',
    reply: 'Added "Milk" to Groceries.',
    timestamp: '6:14 PM',
    group: HistoryGroup.today,
    icon: CategoryIcon.checkCircle,
  ),
  HistoryEntry(
    id: 'h-2',
    command: 'Spent ₹420 today',
    reply: 'Logged ₹420 to daily expenses.',
    timestamp: '2:05 PM',
    group: HistoryGroup.today,
    icon: CategoryIcon.accountBalanceWallet,
  ),
  HistoryEntry(
    id: 'h-3',
    command: 'Call John',
    reply: 'Confirmed and placed call to John.',
    timestamp: '4:30 PM',
    group: HistoryGroup.yesterday,
    icon: CategoryIcon.call,
  ),
  HistoryEntry(
    id: 'h-4',
    command: "What's on tomorrow?",
    reply: '2 meetings: Design sync (10 AM) and Dentist (4 PM).',
    timestamp: '9:15 AM',
    group: HistoryGroup.yesterday,
    icon: CategoryIcon.calendarToday,
  ),
];

const List<TodoItem> kInitialTodos = [
  TodoItem(id: 't-1', title: 'Milk', list: 'Groceries', done: false),
  TodoItem(
      id: 't-2', title: 'Sourdough bread', list: 'Groceries', done: true),
  TodoItem(
      id: 't-3',
      title: 'Review Q4 budget notes',
      list: 'Personal',
      done: false),
];

const List<CalendarEvent> kInitialEvents = [
  CalendarEvent(
      id: 'e-1', title: 'Morning standup', time: '9:30 AM', day: 'Today'),
  CalendarEvent(
      id: 'e-2',
      title: 'Product review with Maya',
      time: '2:00 PM',
      day: 'Today'),
  CalendarEvent(
      id: 'e-3', title: 'Design sync', time: '10:00 AM', day: 'Tomorrow'),
  CalendarEvent(
      id: 'e-4', title: 'Dentist', time: '4:00 PM', day: 'Tomorrow'),
];

const List<ExpenseItem> kInitialExpenses = [
  ExpenseItem(
      id: 'ex-1',
      amount: 420,
      currency: '₹',
      note: 'Daily expenses',
      day: 'Today'),
  ExpenseItem(
      id: 'ex-2',
      amount: 1760,
      currency: '₹',
      note: 'Earlier this week',
      day: 'This week'),
];

const List<ContactItem> kInitialContacts = [
  ContactItem(id: 'c-1', name: 'John', phone: '+91 98201 44210'),
  ContactItem(id: 'c-2', name: 'Maya', phone: '+91 98114 20983'),
  ContactItem(id: 'c-3', name: 'Arjun', phone: '+91 99002 77315'),
];

const List<ConnectorItem> kInitialConnectors = [
  ConnectorItem(
    id: 'google-calendar',
    name: 'Google Calendar',
    description: 'Check your schedule and add new events by voice',
    icon: 'calendar_today',
    connected: false,
    accentBg: true,
  ),
  ConnectorItem(
    id: 'notion',
    name: 'Notion',
    description: 'Save quick voice notes and to-dos to your workspace',
    icon: 'description',
    connected: false,
    accentBg: false,
  ),
];
