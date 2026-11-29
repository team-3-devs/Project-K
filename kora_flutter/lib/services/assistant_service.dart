import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/kora_models.dart';

class AssistantService {
  static const String _geminiApiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  static Future<AssistantActionResponse> processCommand({
    required String command,
    required Map<PermissionKey, bool> permissions,
    required Map<ConfirmPolicyKey, ConfirmPolicyValue> askBeforeDoing,
    required List<TodoItem> todos,
    required List<CalendarEvent> events,
    required List<ExpenseItem> expenses,
    required num weeklyExpenseTotal,
    required List<ContactItem> contacts,
  }) async {
    if (_geminiApiKey.isNotEmpty && _geminiApiKey != 'MY_GEMINI_API_KEY') {
      try {
        return await _callGeminiApi(
          command: command,
          permissions: permissions,
          askBeforeDoing: askBeforeDoing,
          todos: todos,
          events: events,
          expenses: expenses,
          weeklyExpenseTotal: weeklyExpenseTotal,
          contacts: contacts,
        );
      } catch (_) {
        // Fall through to on-device intent engine if network/key fails.
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 350));
    return _processLocally(
      command: command,
      permissions: permissions,
      askBeforeDoing: askBeforeDoing,
      todos: todos,
      events: events,
      weeklyExpenseTotal: weeklyExpenseTotal,
      contacts: contacts,
    );
  }

  static Future<AssistantActionResponse> _callGeminiApi({
    required String command,
    required Map<PermissionKey, bool> permissions,
    required Map<ConfirmPolicyKey, ConfirmPolicyValue> askBeforeDoing,
    required List<TodoItem> todos,
    required List<CalendarEvent> events,
    required List<ExpenseItem> expenses,
    required num weeklyExpenseTotal,
    required List<ContactItem> contacts,
  }) async {
    final sendingPolicy =
        askBeforeDoing[ConfirmPolicyKey.sendingMessages] ==
                ConfirmPolicyValue.alwaysAllow
            ? 'always_allow'
            : 'ask_first';
    final callingPolicy =
        askBeforeDoing[ConfirmPolicyKey.makingCalls] ==
                ConfirmPolicyValue.alwaysAllow
            ? 'always_allow'
            : 'ask_first';
    final deletingPolicy =
        askBeforeDoing[ConfirmPolicyKey.deletingItems] ==
                ConfirmPolicyValue.alwaysAllow
            ? 'always_allow'
            : 'ask_first';

    final systemInstruction = '''You are Kora, a calm, concise, privacy-first personal voice assistant.
Analyze the user's command and return a structured JSON action plus a short, warm, natural 1-sentence reply (max 2 sentences).

Current user permissions:
- Calendar access: ${permissions[PermissionKey.calendar] == true ? "GRANTED" : "DENIED"}
- To-do list access: ${permissions[PermissionKey.todos] == true ? "GRANTED" : "DENIED"}
- Phone access: ${permissions[PermissionKey.phone] == true ? "GRANTED" : "DENIED"}
- Expenses access: ${permissions[PermissionKey.expenses] == true ? "GRANTED" : "DENIED"}

Ask-before-doing policies:
- Sending messages: $sendingPolicy
- Making calls: $callingPolicy
- Deleting items: $deletingPolicy

User's current data:
- To-dos: ${jsonEncode(todos.map((e) => e.toJson()).toList())}
- Calendar events: ${jsonEncode(events.map((e) => e.toJson()).toList())}
- Today's expenses: ${jsonEncode(expenses.map((e) => e.toJson()).toList())} (Weekly total before this command: ₹$weeklyExpenseTotal)
- Contacts: ${jsonEncode(contacts.map((e) => e.toJson()).toList())}
- Current local time: ${DateTime.now().toIso8601String()}

Rules:
1. If the user asks to perform an action for a service whose permission is DENIED, set actionType to "permission_denied", set blockedByPermission to that service key ("calendar", "todos", "phone", or "expenses"), and gently inform them that access is currently off in Settings.
2. If the user asks to make a call (and Phone is GRANTED), set actionType to "place_call", contactName, and set requiresConfirmation to ${callingPolicy == "ask_first"}.
3. If the user asks to send a message, set actionType to "send_message", contactName, messageBody, and set requiresConfirmation to ${sendingPolicy == "ask_first"}.
4. If the user asks to delete/remove a to-do item, set actionType to "delete_todo", todoTitle, and set requiresConfirmation to ${deletingPolicy == "ask_first"}.
5. If the user asks to add a to-do / reminder / grocery item (and To-do list is GRANTED), set actionType to "add_todo", todoTitle, todoList ("Groceries" or "Personal").
6. If the user asks to check off / complete a task, set actionType to "complete_todo", todoTitle.
7. If the user logs an expense / spending (and Expenses is GRANTED), set actionType to "add_expense", expenseAmount, expenseNote, and in reply include the new weekly total.
8. If the user asks what's on today or tomorrow (and Calendar is GRANTED), set actionType to "list_events".
9. If the user asks to schedule/add a calendar event (and Calendar is GRANTED), set actionType to "add_event", eventTitle, eventTime, eventDay ("Today" or "Tomorrow").
10. Otherwise, set actionType to "general_reply".''';

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$_geminiApiKey',
    );
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'systemInstruction': {
          'parts': [
            {'text': systemInstruction}
          ]
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': command}
            ]
          }
        ],
        'generationConfig': {
          'responseMimeType': 'application/json',
          'responseSchema': {
            'type': 'OBJECT',
            'properties': {
              'actionType': {'type': 'STRING'},
              'reply': {'type': 'STRING'},
              'requiresConfirmation': {'type': 'BOOLEAN'},
              'blockedByPermission': {'type': 'STRING'},
              'todoTitle': {'type': 'STRING'},
              'todoList': {'type': 'STRING'},
              'expenseAmount': {'type': 'NUMBER'},
              'expenseNote': {'type': 'STRING'},
              'eventTitle': {'type': 'STRING'},
              'eventTime': {'type': 'STRING'},
              'eventDay': {'type': 'STRING'},
              'contactName': {'type': 'STRING'},
              'messageBody': {'type': 'STRING'},
              'categoryIcon': {'type': 'STRING'},
            },
            'required': [
              'actionType',
              'reply',
              'requiresConfirmation',
              'categoryIcon',
            ],
          },
        },
      }),
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('Gemini error ${resp.statusCode}');
    }
    final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>?;
    final text = candidates?.first['content']['parts'][0]['text'] as String?;
    if (text == null || text.isEmpty) {
      throw Exception('Empty Gemini response');
    }
    return AssistantActionResponse.fromJson(
      jsonDecode(text) as Map<String, dynamic>,
    );
  }

  static AssistantActionResponse _processLocally({
    required String command,
    required Map<PermissionKey, bool> permissions,
    required Map<ConfirmPolicyKey, ConfirmPolicyValue> askBeforeDoing,
    required List<TodoItem> todos,
    required List<CalendarEvent> events,
    required num weeklyExpenseTotal,
    required List<ContactItem> contacts,
  }) {
    final lower = command.toLowerCase().trim();

    // 1. Place call
    if (RegExp(r'\b(call|dial|ring)\b').hasMatch(lower)) {
      if (permissions[PermissionKey.phone] != true) {
        return const AssistantActionResponse(
          actionType: 'permission_denied',
          blockedByPermission: 'phone',
          requiresConfirmation: false,
          reply:
              'Phone access is currently turned off in Settings. Turn it on whenever you want me to place calls.',
          categoryIcon: CategoryIcon.call,
        );
      }
      final matched = _matchContact(lower, contacts) ??
          _extractAfterKeyword(command, ['call', 'dial', 'ring']) ??
          'Contact';
      final askFirst = askBeforeDoing[ConfirmPolicyKey.makingCalls] ==
          ConfirmPolicyValue.askFirst;
      return AssistantActionResponse(
        actionType: 'place_call',
        contactName: matched,
        requiresConfirmation: askFirst,
        reply: askFirst
            ? 'Ready to call $matched. Confirm to place the call?'
            : 'Placed a call to $matched.',
        categoryIcon: CategoryIcon.call,
      );
    }

    // 2. Send message
    if (RegExp(r'\b(text|message|whatsapp|send)\b').hasMatch(lower)) {
      final matched = _matchContact(lower, contacts) ?? 'John';
      final askFirst = askBeforeDoing[ConfirmPolicyKey.sendingMessages] ==
          ConfirmPolicyValue.askFirst;
      return AssistantActionResponse(
        actionType: 'send_message',
        contactName: matched,
        messageBody: command,
        requiresConfirmation: askFirst,
        reply: askFirst
            ? 'Ready to send a message to $matched. Would you like me to send it?'
            : 'Sent your message to $matched.',
        categoryIcon: CategoryIcon.chat,
      );
    }

    // 3. Log expense
    final expenseMatch =
        RegExp(r'(?:₹|rs\.?|inr|\$)?\s*(\d+(?:\.\d+)?)').firstMatch(lower);
    if (RegExp(r'\b(spent|spend|expense|paid|cost|bought|log)\b')
            .hasMatch(lower) &&
        expenseMatch != null) {
      if (permissions[PermissionKey.expenses] != true) {
        return const AssistantActionResponse(
          actionType: 'permission_denied',
          blockedByPermission: 'expenses',
          requiresConfirmation: false,
          reply:
              'Expenses access is currently off in Settings. Enable it to log daily spending.',
          categoryIcon: CategoryIcon.accountBalanceWallet,
        );
      }
      final amount = num.tryParse(expenseMatch.group(1) ?? '0') ?? 0;
      final newTotal = weeklyExpenseTotal + amount;
      return AssistantActionResponse(
        actionType: 'add_expense',
        expenseAmount: amount,
        expenseNote: 'Daily expenses',
        requiresConfirmation: false,
        reply:
            'Logged ₹${formatIndianNumber(amount)} under today\'s expenses. Your weekly total is ₹${formatIndianNumber(newTotal)}.',
        categoryIcon: CategoryIcon.accountBalanceWallet,
      );
    }

    // 4. Calendar query / schedule
    if (RegExp(r'\b(calendar|meeting|meetings|schedule|event|today|tomorrow)\b')
            .hasMatch(lower) &&
        !RegExp(r'\b(spent|spend|add .* to-?do|milk|task)\b').hasMatch(lower)) {
      if (permissions[PermissionKey.calendar] != true) {
        return const AssistantActionResponse(
          actionType: 'permission_denied',
          blockedByPermission: 'calendar',
          requiresConfirmation: false,
          reply:
              'Calendar access is currently turned off in Settings. Turn it on to check or add events.',
          categoryIcon: CategoryIcon.calendarToday,
        );
      }

      if (RegExp(r'\b(add|schedule|book|create|set)\b').hasMatch(lower)) {
        final day = lower.contains('tomorrow') ? 'Tomorrow' : 'Today';
        final timeMatch =
            RegExp(r'(\d{1,2}(?::\d{2})?\s*(?:am|pm))', caseSensitive: false)
                .firstMatch(command);
        final time = timeMatch?.group(1)?.toUpperCase() ?? '3:00 PM';
        var title = command
            .replaceAll(
                RegExp(
                    r'\b(add|schedule|book|create|set|calendar|event|for|at|on|today|tomorrow)\b',
                    caseSensitive: false),
                '')
            .replaceAll(
                RegExp(r'\d{1,2}(?::\d{2})?\s*(?:am|pm)',
                    caseSensitive: false),
                '')
            .trim();
        if (title.isEmpty) title = 'New event';
        title = _capitalize(title);
        return AssistantActionResponse(
          actionType: 'add_event',
          eventTitle: title,
          eventTime: time,
          eventDay: day,
          requiresConfirmation: false,
          reply: 'Scheduled "$title" for $day at $time.',
          categoryIcon: CategoryIcon.calendarToday,
        );
      }

      final day = lower.contains('tomorrow') ? 'Tomorrow' : 'Today';
      final matching = events.where((e) => e.day == day).toList();
      final reply = matching.isEmpty
          ? 'Your calendar is completely clear for $day.'
          : '${matching.length} ${matching.length == 1 ? 'event' : 'events'} ${day.toLowerCase()}: ${matching.map((e) => '${e.title} (${e.time})').join(' and ')}.';
      return AssistantActionResponse(
        actionType: 'list_events',
        requiresConfirmation: false,
        reply: reply,
        categoryIcon: CategoryIcon.calendarToday,
      );
    }

    // 5. Delete to-do
    if (RegExp(r'\b(delete|remove)\b').hasMatch(lower)) {
      if (permissions[PermissionKey.todos] != true) {
        return const AssistantActionResponse(
          actionType: 'permission_denied',
          blockedByPermission: 'todos',
          requiresConfirmation: false,
          reply:
              'To-do list access is currently turned off in Settings. Turn it on to manage tasks.',
          categoryIcon: CategoryIcon.checkCircle,
        );
      }
      final title = _extractTodoTitle(command) ??
          (todos.isNotEmpty ? todos.first.title : 'item');
      final askFirst = askBeforeDoing[ConfirmPolicyKey.deletingItems] ==
          ConfirmPolicyValue.askFirst;
      return AssistantActionResponse(
        actionType: 'delete_todo',
        todoTitle: title,
        requiresConfirmation: askFirst,
        reply: askFirst
            ? 'Remove "$title" from your to-do list?'
            : 'Removed "$title" from your to-do list.',
        categoryIcon: CategoryIcon.checkCircle,
      );
    }

    // 6. Complete to-do
    if (RegExp(r'\b(complete|check off|finish|done|mark)\b').hasMatch(lower)) {
      if (permissions[PermissionKey.todos] != true) {
        return const AssistantActionResponse(
          actionType: 'permission_denied',
          blockedByPermission: 'todos',
          requiresConfirmation: false,
          reply:
              'To-do list access is currently turned off in Settings. Turn it on to manage tasks.',
          categoryIcon: CategoryIcon.checkCircle,
        );
      }
      final title = _extractTodoTitle(command) ?? 'Milk';
      return AssistantActionResponse(
        actionType: 'complete_todo',
        todoTitle: title,
        requiresConfirmation: false,
        reply: 'Checked off "$title" on your to-do list.',
        categoryIcon: CategoryIcon.checkCircle,
      );
    }

    // 7. Add to-do
    if (RegExp(r'\b(add|remind|buy|todo|to-do|list|task)\b').hasMatch(lower)) {
      if (permissions[PermissionKey.todos] != true) {
        return const AssistantActionResponse(
          actionType: 'permission_denied',
          blockedByPermission: 'todos',
          requiresConfirmation: false,
          reply:
              'To-do list access is currently turned off in Settings. Enable it in Settings to add tasks.',
          categoryIcon: CategoryIcon.checkCircle,
        );
      }
      final title = _extractTodoTitle(command) ?? 'New task';
      final isGrocery = RegExp(
              r'\b(milk|oat|bread|eggs|coffee|fruit|groceries|butter|tea)\b')
          .hasMatch(lower);
      final listName = isGrocery ? 'Groceries' : 'Personal';
      return AssistantActionResponse(
        actionType: 'add_todo',
        todoTitle: title,
        todoList: listName,
        requiresConfirmation: false,
        reply: 'Added "$title" to your $listName to-do list.',
        categoryIcon: CategoryIcon.checkCircle,
      );
    }

    // 8. General calm reply
    return const AssistantActionResponse(
      actionType: 'general_reply',
      requiresConfirmation: false,
      reply:
          'Got it — you can ask me about your calendar, to-dos, calls, or daily expenses anytime.',
      categoryIcon: CategoryIcon.autoAwesome,
    );
  }

  static String? _matchContact(String lower, List<ContactItem> contacts) {
    for (final c in contacts) {
      if (lower.contains(c.name.toLowerCase())) {
        return c.name;
      }
    }
    return null;
  }

  static String? _extractAfterKeyword(String input, List<String> keywords) {
    for (final kw in keywords) {
      final m = RegExp('\\b$kw\\s+(.+)', caseSensitive: false).firstMatch(input);
      if (m != null) {
        final rest = m.group(1)?.trim();
        if (rest != null && rest.isNotEmpty) {
          return _capitalize(rest);
        }
      }
    }
    return null;
  }

  static String? _extractTodoTitle(String input) {
    var cleaned = input
        .replaceAll(
            RegExp(
                r'\b(add|remove|delete|complete|check off|finish|mark|as done|to my|from my|on my|to-do list|todo list|groceries|list|please|remind me to|buy)\b',
                caseSensitive: false),
            '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return null;
    return _capitalize(cleaned);
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }
}
