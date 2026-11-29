enum KoraThemeMode { dark, light }

enum OrbState { idle, listening, speaking }

enum TabId { assistant, history, settings, connectors }

enum PermissionKey { calendar, todos, phone, expenses }

enum ConfirmPolicyKey { sendingMessages, makingCalls, deletingItems }

enum ConfirmPolicyValue { askFirst, alwaysAllow }

enum HistoryGroup { today, yesterday, earlier }

enum CategoryIcon {
  checkCircle,
  accountBalanceWallet,
  call,
  calendarToday,
  chat,
  autoAwesome,
}

String categoryIconToString(CategoryIcon icon) {
  switch (icon) {
    case CategoryIcon.checkCircle:
      return 'check_circle';
    case CategoryIcon.accountBalanceWallet:
      return 'account_balance_wallet';
    case CategoryIcon.call:
      return 'call';
    case CategoryIcon.calendarToday:
      return 'calendar_today';
    case CategoryIcon.chat:
      return 'chat';
    case CategoryIcon.autoAwesome:
      return 'auto_awesome';
  }
}

CategoryIcon categoryIconFromString(String? value) {
  switch (value) {
    case 'check_circle':
      return CategoryIcon.checkCircle;
    case 'account_balance_wallet':
      return CategoryIcon.accountBalanceWallet;
    case 'call':
      return CategoryIcon.call;
    case 'calendar_today':
      return CategoryIcon.calendarToday;
    case 'chat':
      return CategoryIcon.chat;
    default:
      return CategoryIcon.autoAwesome;
  }
}

class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.command,
    required this.reply,
    required this.timestamp,
    required this.group,
    required this.icon,
  });

  final String id;
  final String command;
  final String reply;
  final String timestamp;
  final HistoryGroup group;
  final CategoryIcon icon;

  Map<String, dynamic> toJson() => {
        'id': id,
        'command': command,
        'reply': reply,
        'timestamp': timestamp,
        'group': group == HistoryGroup.today
            ? 'Today'
            : group == HistoryGroup.yesterday
                ? 'Yesterday'
                : 'Earlier',
        'icon': categoryIconToString(icon),
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    final g = json['group'] as String?;
    return HistoryEntry(
      id: json['id'] as String? ?? '',
      command: json['command'] as String? ?? '',
      reply: json['reply'] as String? ?? '',
      timestamp: json['timestamp'] as String? ?? '',
      group: g == 'Today'
          ? HistoryGroup.today
          : g == 'Yesterday'
              ? HistoryGroup.yesterday
              : HistoryGroup.earlier,
      icon: categoryIconFromString(json['icon'] as String?),
    );
  }
}

class TodoItem {
  const TodoItem({
    required this.id,
    required this.title,
    required this.list,
    required this.done,
  });

  final String id;
  final String title;
  final String list;
  final bool done;

  TodoItem copyWith({bool? done}) => TodoItem(
        id: id,
        title: title,
        list: list,
        done: done ?? this.done,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'list': list,
        'done': done,
      };

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        list: json['list'] as String? ?? 'Personal',
        done: json['done'] as bool? ?? false,
      );
}

class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.time,
    required this.day,
  });

  final String id;
  final String title;
  final String time;
  final String day; // 'Today' | 'Tomorrow'

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'time': time,
        'day': day,
      };

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        time: json['time'] as String? ?? '',
        day: json['day'] == 'Tomorrow' ? 'Tomorrow' : 'Today',
      );
}

class ExpenseItem {
  const ExpenseItem({
    required this.id,
    required this.amount,
    required this.currency,
    required this.note,
    required this.day,
  });

  final String id;
  final num amount;
  final String currency;
  final String note;
  final String day;

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'currency': currency,
        'note': note,
        'day': day,
      };

  factory ExpenseItem.fromJson(Map<String, dynamic> json) => ExpenseItem(
        id: json['id'] as String? ?? '',
        amount: json['amount'] as num? ?? 0,
        currency: json['currency'] as String? ?? '₹',
        note: json['note'] as String? ?? 'Daily expenses',
        day: json['day'] as String? ?? 'Today',
      );
}

class ContactItem {
  const ContactItem({
    required this.id,
    required this.name,
    required this.phone,
  });

  final String id;
  final String name;
  final String phone;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
      };
}

class ConnectorItem {
  const ConnectorItem({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.connected,
    this.accountLabel,
    required this.accentBg,
  });

  final String id; // 'google-calendar' | 'notion'
  final String name;
  final String description;
  final String icon;
  final bool connected;
  final String? accountLabel;
  final bool accentBg;

  ConnectorItem copyWith({
    bool? connected,
    String? accountLabel,
    bool clearAccountLabel = false,
  }) =>
      ConnectorItem(
        id: id,
        name: name,
        description: description,
        icon: icon,
        connected: connected ?? this.connected,
        accountLabel:
            clearAccountLabel ? null : (accountLabel ?? this.accountLabel),
        accentBg: accentBg,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'icon': icon,
        'connected': connected,
        'accountLabel': accountLabel,
        'accentBg': accentBg,
      };

  factory ConnectorItem.fromJson(Map<String, dynamic> json) => ConnectorItem(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        icon: json['icon'] as String? ?? 'extension',
        connected: json['connected'] as bool? ?? false,
        accountLabel: json['accountLabel'] as String?,
        accentBg: json['accentBg'] as bool? ?? false,
      );
}

class AssistantActionResponse {
  const AssistantActionResponse({
    required this.actionType,
    required this.reply,
    required this.requiresConfirmation,
    this.blockedByPermission,
    this.todoTitle,
    this.todoList,
    this.expenseAmount,
    this.expenseNote,
    this.eventTitle,
    this.eventTime,
    this.eventDay,
    this.contactName,
    this.messageBody,
    required this.categoryIcon,
  });

  final String actionType;
  final String reply;
  final bool requiresConfirmation;
  final String? blockedByPermission;
  final String? todoTitle;
  final String? todoList;
  final num? expenseAmount;
  final String? expenseNote;
  final String? eventTitle;
  final String? eventTime;
  final String? eventDay;
  final String? contactName;
  final String? messageBody;
  final CategoryIcon categoryIcon;

  AssistantActionResponse copyWith({
    String? reply,
    bool? requiresConfirmation,
  }) =>
      AssistantActionResponse(
        actionType: actionType,
        reply: reply ?? this.reply,
        requiresConfirmation: requiresConfirmation ?? this.requiresConfirmation,
        blockedByPermission: blockedByPermission,
        todoTitle: todoTitle,
        todoList: todoList,
        expenseAmount: expenseAmount,
        expenseNote: expenseNote,
        eventTitle: eventTitle,
        eventTime: eventTime,
        eventDay: eventDay,
        contactName: contactName,
        messageBody: messageBody,
        categoryIcon: categoryIcon,
      );

  factory AssistantActionResponse.fromJson(Map<String, dynamic> json) {
    final blocked = json['blockedByPermission'] as String?;
    return AssistantActionResponse(
      actionType: json['actionType'] as String? ?? 'general_reply',
      reply: json['reply'] as String? ?? '',
      requiresConfirmation: json['requiresConfirmation'] as bool? ?? false,
      blockedByPermission:
          (blocked != null && blocked.isNotEmpty) ? blocked : null,
      todoTitle: json['todoTitle'] as String?,
      todoList: json['todoList'] as String?,
      expenseAmount: json['expenseAmount'] as num?,
      expenseNote: json['expenseNote'] as String?,
      eventTitle: json['eventTitle'] as String?,
      eventTime: json['eventTime'] as String?,
      eventDay: json['eventDay'] as String?,
      contactName: json['contactName'] as String?,
      messageBody: json['messageBody'] as String?,
      categoryIcon: categoryIconFromString(json['categoryIcon'] as String?),
    );
  }
}

class PendingConfirmation {
  const PendingConfirmation({
    required this.command,
    required this.action,
  });

  final String command;
  final AssistantActionResponse action;
}

String formatIndianNumber(num value) {
  final intVal = value.round();
  final str = intVal.abs().toString();
  if (str.length <= 3) {
    return intVal < 0 ? '-$str' : str;
  }
  final lastThree = str.substring(str.length - 3);
  var rest = str.substring(0, str.length - 3);
  final chunks = <String>[];
  while (rest.length > 2) {
    chunks.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) {
    chunks.insert(0, rest);
  }
  final formatted = '${chunks.join(',')},$lastThree';
  return intVal < 0 ? '-$formatted' : formatted;
}
