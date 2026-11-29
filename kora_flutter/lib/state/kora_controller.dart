import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../data/initial_state.dart';
import '../models/kora_models.dart';
import '../services/assistant_service.dart';

class KoraController extends ChangeNotifier {
  KoraController() {
    _init();
  }

  SharedPreferences? _prefs;
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _speechAvailable = false;

  KoraThemeMode theme = KoraThemeMode.dark;
  bool onboardingComplete = false;
  TabId activeTab = TabId.assistant;

  // Assistant state (defaults to Listening Hero state)
  OrbState orbState = OrbState.listening;
  String transcript = '"Add milk to my to-do list"';
  String replyText = 'Added "Milk" to your Groceries to-do list.';
  String replyTimestamp = 'Just now';
  bool showReplyCard = true;
  bool isProcessing = false;
  String? errorMessage;
  PendingConfirmation? pendingConfirmation;
  String? blockedPermission;

  // Voice & TTS state
  bool voiceListeningActive = false;
  String liveSpeechText = '';
  bool isSpeakingAloud = false;
  String _finalCapturedSpeech = '';

  // Permissions, policies, connectors & workspace data
  bool isPaused = false;
  Map<PermissionKey, bool> permissions = Map.of(kInitialPermissions);
  Map<ConfirmPolicyKey, ConfirmPolicyValue> askBeforeDoing =
      Map.of(kInitialAskBeforeDoing);
  List<HistoryEntry> history = List.of(kInitialHistory);
  List<TodoItem> todos = List.of(kInitialTodos);
  List<CalendarEvent> events = List.of(kInitialEvents);
  List<ExpenseItem> expenses = List.of(kInitialExpenses);
  List<ConnectorItem> connectors = List.of(kInitialConnectors);

  bool get isDark => theme == KoraThemeMode.dark;
  int get connectedCount => connectors.where((c) => c.connected).length;

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadPersisted();
    notifyListeners();

    try {
      await _tts.setSpeechRate(0.52);
      _tts.setStartHandler(() {
        isSpeakingAloud = true;
        notifyListeners();
      });
      _tts.setCompletionHandler(() {
        isSpeakingAloud = false;
        notifyListeners();
      });
      _tts.setCancelHandler(() {
        isSpeakingAloud = false;
        notifyListeners();
      });
      _tts.setErrorHandler((_) {
        isSpeakingAloud = false;
        notifyListeners();
      });
    } catch (_) {}
  }

  void _loadPersisted() {
    final p = _prefs;
    if (p == null) return;

    final storedTheme = _readJson<String>('kora_theme');
    if (storedTheme == 'light') {
      theme = KoraThemeMode.light;
    } else if (storedTheme == 'dark') {
      theme = KoraThemeMode.dark;
    }

    onboardingComplete = _readJson<bool>('kora_onboarding_done') ?? false;
    isPaused = _readJson<bool>('kora_paused') ?? false;

    final permMap = _readJson<Map<String, dynamic>>('kora_permissions');
    if (permMap != null) {
      permissions = {
        PermissionKey.calendar:
            permMap['calendar'] as bool? ?? kInitialPermissions[PermissionKey.calendar]!,
        PermissionKey.todos:
            permMap['todos'] as bool? ?? kInitialPermissions[PermissionKey.todos]!,
        PermissionKey.phone:
            permMap['phone'] as bool? ?? kInitialPermissions[PermissionKey.phone]!,
        PermissionKey.expenses:
            permMap['expenses'] as bool? ?? kInitialPermissions[PermissionKey.expenses]!,
      };
    }

    final policyMap = _readJson<Map<String, dynamic>>('kora_ask_before');
    if (policyMap != null) {
      askBeforeDoing = {
        ConfirmPolicyKey.sendingMessages:
            policyMap['sendingMessages'] == 'always_allow'
                ? ConfirmPolicyValue.alwaysAllow
                : ConfirmPolicyValue.askFirst,
        ConfirmPolicyKey.makingCalls:
            policyMap['makingCalls'] == 'always_allow'
                ? ConfirmPolicyValue.alwaysAllow
                : ConfirmPolicyValue.askFirst,
        ConfirmPolicyKey.deletingItems:
            policyMap['deletingItems'] == 'always_allow'
                ? ConfirmPolicyValue.alwaysAllow
                : ConfirmPolicyValue.askFirst,
      };
    }

    final historyList = _readJson<List<dynamic>>('kora_history');
    if (historyList != null) {
      history = historyList
          .whereType<Map<String, dynamic>>()
          .map(HistoryEntry.fromJson)
          .toList();
    }

    final todoList = _readJson<List<dynamic>>('kora_todos');
    if (todoList != null) {
      todos = todoList
          .whereType<Map<String, dynamic>>()
          .map(TodoItem.fromJson)
          .toList();
    }

    final eventList = _readJson<List<dynamic>>('kora_events');
    if (eventList != null) {
      events = eventList
          .whereType<Map<String, dynamic>>()
          .map(CalendarEvent.fromJson)
          .toList();
    }

    final expenseList = _readJson<List<dynamic>>('kora_expenses');
    if (expenseList != null) {
      expenses = expenseList
          .whereType<Map<String, dynamic>>()
          .map(ExpenseItem.fromJson)
          .toList();
    }

    final connectorList = _readJson<List<dynamic>>('kora_connectors');
    if (connectorList != null) {
      connectors = connectorList
          .whereType<Map<String, dynamic>>()
          .map(ConnectorItem.fromJson)
          .toList();
    }
  }

  T? _readJson<T>(String key) {
    try {
      final raw = _prefs?.getString(key);
      if (raw == null) return null;
      return jsonDecode(raw) as T?;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveAll() async {
    final p = _prefs;
    if (p == null) return;
    try {
      await p.setString(
          'kora_theme', jsonEncode(isDark ? 'dark' : 'light'));
      await p.setString(
          'kora_onboarding_done', jsonEncode(onboardingComplete));
      await p.setString('kora_paused', jsonEncode(isPaused));
      await p.setString(
        'kora_permissions',
        jsonEncode({
          'calendar': permissions[PermissionKey.calendar],
          'todos': permissions[PermissionKey.todos],
          'phone': permissions[PermissionKey.phone],
          'expenses': permissions[PermissionKey.expenses],
        }),
      );
      await p.setString(
        'kora_ask_before',
        jsonEncode({
          'sendingMessages':
              askBeforeDoing[ConfirmPolicyKey.sendingMessages] ==
                      ConfirmPolicyValue.alwaysAllow
                  ? 'always_allow'
                  : 'ask_first',
          'makingCalls': askBeforeDoing[ConfirmPolicyKey.makingCalls] ==
                  ConfirmPolicyValue.alwaysAllow
              ? 'always_allow'
              : 'ask_first',
          'deletingItems': askBeforeDoing[ConfirmPolicyKey.deletingItems] ==
                  ConfirmPolicyValue.alwaysAllow
              ? 'always_allow'
              : 'ask_first',
        }),
      );
      await p.setString(
          'kora_history', jsonEncode(history.map((e) => e.toJson()).toList()));
      await p.setString(
          'kora_todos', jsonEncode(todos.map((e) => e.toJson()).toList()));
      await p.setString(
          'kora_events', jsonEncode(events.map((e) => e.toJson()).toList()));
      await p.setString(
          'kora_expenses', jsonEncode(expenses.map((e) => e.toJson()).toList()));
      await p.setString('kora_connectors',
          jsonEncode(connectors.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }

  void toggleTheme() {
    theme = isDark ? KoraThemeMode.light : KoraThemeMode.dark;
    notifyListeners();
    _saveAll();
  }

  void setTheme(KoraThemeMode next) {
    theme = next;
    notifyListeners();
    _saveAll();
  }

  void completeOnboarding() {
    onboardingComplete = true;
    notifyListeners();
    _saveAll();
  }

  void replayOnboarding() {
    onboardingComplete = false;
    notifyListeners();
    _saveAll();
  }

  void selectTab(TabId tab) {
    activeTab = tab;
    notifyListeners();
  }

  void togglePaused() {
    isPaused = !isPaused;
    notifyListeners();
    _saveAll();
  }

  void resumeAssistant() {
    isPaused = false;
    notifyListeners();
    _saveAll();
  }

  void setOrbStatePreview(OrbState next) {
    if (voiceListeningActive) {
      _stopListeningInternal();
    }
    orbState = next;
    errorMessage = null;
    pendingConfirmation = null;
    blockedPermission = null;

    if (next == OrbState.idle) {
      transcript = 'Tap the orb to speak';
      showReplyCard = false;
    } else if (next == OrbState.listening) {
      transcript = '"Add milk to my to-do list"';
      replyText = 'Added "Milk" to your Groceries to-do list.';
      replyTimestamp = 'Just now';
      showReplyCard = true;
    } else {
      final weeklyTotal =
          expenses.fold<num>(0, (sum, item) => sum + item.amount);
      transcript = '"Spent ₹420 today"';
      replyText =
          'Logged ₹420 under today\'s expenses. Your weekly total is ₹${formatIndianNumber(weeklyTotal)}.';
      replyTimestamp = 'Just now';
      showReplyCard = true;
    }
    notifyListeners();
  }

  Future<void> handleOrbTap() async {
    if (isPaused) {
      resumeAssistant();
      return;
    }

    if (voiceListeningActive) {
      await _stopListeningInternal();
      final spoken = liveSpeechText.trim();
      liveSpeechText = '';
      if (spoken.isNotEmpty) {
        await submitCommand(spoken);
      } else {
        orbState = OrbState.idle;
        notifyListeners();
      }
      return;
    }

    try {
      if (!_speechAvailable) {
        _speechAvailable = await _speech.initialize(
          onStatus: (status) {
            if ((status == 'done' || status == 'notListening') &&
                voiceListeningActive) {
              voiceListeningActive = false;
              final spoken = _finalCapturedSpeech.trim();
              _finalCapturedSpeech = '';
              liveSpeechText = '';
              if (spoken.isNotEmpty) {
                submitCommand(spoken);
              } else {
                notifyListeners();
              }
            }
          },
          onError: (_) {
            voiceListeningActive = false;
            orbState = OrbState.idle;
            notifyListeners();
          },
        );
      }

      if (!_speechAvailable) {
        _cycleOrbStateFallback();
        return;
      }

      liveSpeechText = '';
      _finalCapturedSpeech = '';
      voiceListeningActive = true;
      orbState = OrbState.listening;
      notifyListeners();

      await _speech.listen(
        localeId: 'en_US',
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
        ),
        onResult: (result) {
          final words = result.recognizedWords.trim();
          if (words.isNotEmpty) {
            liveSpeechText = words;
            if (result.finalResult) {
              _finalCapturedSpeech = words;
            }
            notifyListeners();
          }
        },
      );
    } catch (_) {
      voiceListeningActive = false;
      _cycleOrbStateFallback();
    }
  }

  Future<void> _stopListeningInternal() async {
    voiceListeningActive = false;
    try {
      await _speech.stop();
    } catch (_) {}
  }

  void _cycleOrbStateFallback() {
    const order = [OrbState.idle, OrbState.listening, OrbState.speaking];
    final next = order[(order.indexOf(orbState) + 1) % order.length];
    setOrbStatePreview(next);
  }

  Future<void> toggleSpeakReply() async {
    if (replyText.isEmpty) return;
    try {
      if (isSpeakingAloud) {
        await _tts.stop();
        isSpeakingAloud = false;
        notifyListeners();
        return;
      }
      await _tts.stop();
      isSpeakingAloud = true;
      notifyListeners();
      await _tts.speak(replyText);
    } catch (_) {
      isSpeakingAloud = false;
      notifyListeners();
    }
  }

  Future<void> submitCommand(String rawCommand) async {
    final command = rawCommand.trim();
    if (command.isEmpty) return;

    activeTab = TabId.assistant;

    if (isPaused) {
      showReplyCard = true;
      orbState = OrbState.idle;
      notifyListeners();
      return;
    }

    errorMessage = null;
    pendingConfirmation = null;
    blockedPermission = null;
    transcript = '"$command"';
    orbState = OrbState.listening;
    showReplyCard = true;
    isProcessing = true;
    notifyListeners();

    try {
      final weeklyExpenseTotal =
          expenses.fold<num>(0, (sum, item) => sum + item.amount);
      final action = await AssistantService.processCommand(
        command: command,
        permissions: permissions,
        askBeforeDoing: askBeforeDoing,
        todos: todos,
        events: events,
        expenses: expenses,
        weeklyExpenseTotal: weeklyExpenseTotal,
        contacts: kInitialContacts,
      );

      orbState = OrbState.speaking;
      replyTimestamp = 'Just now';
      replyText = action.reply;

      if (action.actionType == 'permission_denied' &&
          action.blockedByPermission != null) {
        blockedPermission = action.blockedByPermission;
        return;
      }

      if (action.requiresConfirmation) {
        pendingConfirmation = PendingConfirmation(command: command, action: action);
        return;
      }

      _applyAssistantAction(command, action);
    } catch (err) {
      errorMessage = err.toString();
      orbState = OrbState.idle;
    } finally {
      isProcessing = false;
      notifyListeners();
    }
  }

  void _applyAssistantAction(String command, AssistantActionResponse action) {
    final now = DateTime.now();
    final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minStr = now.minute.toString().padLeft(2, '0');
    final amPm = now.hour >= 12 ? 'PM' : 'AM';
    final nowTime = '$hour12:$minStr $amPm';
    final ts = now.millisecondsSinceEpoch;

    if (action.actionType == 'add_todo' &&
        action.todoTitle != null &&
        action.todoTitle!.isNotEmpty) {
      final newTodo = TodoItem(
        id: 't-$ts',
        title: action.todoTitle!,
        list: action.todoList ?? 'Personal',
        done: false,
      );
      todos = [newTodo, ...todos];
    } else if (action.actionType == 'complete_todo' &&
        action.todoTitle != null &&
        action.todoTitle!.isNotEmpty) {
      final needle = action.todoTitle!.toLowerCase();
      todos = todos
          .map((t) =>
              t.title.toLowerCase().contains(needle) ? t.copyWith(done: true) : t)
          .toList();
    } else if (action.actionType == 'delete_todo' &&
        action.todoTitle != null &&
        action.todoTitle!.isNotEmpty) {
      final needle = action.todoTitle!.toLowerCase();
      todos = todos
          .where((t) => !t.title.toLowerCase().contains(needle))
          .toList();
    } else if (action.actionType == 'add_expense' &&
        action.expenseAmount != null) {
      final newExp = ExpenseItem(
        id: 'ex-$ts',
        amount: action.expenseAmount!,
        currency: '₹',
        note: action.expenseNote ?? 'Daily expense',
        day: 'Today',
      );
      expenses = [newExp, ...expenses];
    } else if (action.actionType == 'add_event' &&
        action.eventTitle != null &&
        action.eventTitle!.isNotEmpty) {
      final newEv = CalendarEvent(
        id: 'ev-$ts',
        title: action.eventTitle!,
        time: action.eventTime ?? '3:00 PM',
        day: action.eventDay == 'Tomorrow' ? 'Tomorrow' : 'Today',
      );
      events = [...events, newEv];
    }

    final newEntry = HistoryEntry(
      id: 'h-$ts',
      command: command,
      reply: action.reply,
      timestamp: nowTime,
      group: HistoryGroup.today,
      icon: action.categoryIcon,
    );
    history = [newEntry, ...history];
    _saveAll();
  }

  void confirmPending() {
    final pending = pendingConfirmation;
    if (pending == null) return;
    final command = pending.command;
    final action = pending.action;
    var confirmedReply = action.reply;
    if (action.actionType == 'place_call') {
      confirmedReply =
          'Confirmed and placed call to ${action.contactName ?? 'contact'}.';
    } else if (action.actionType == 'send_message') {
      confirmedReply =
          'Confirmed and sent message to ${action.contactName ?? 'contact'}.';
    } else if (action.actionType == 'delete_todo') {
      confirmedReply =
          'Removed "${action.todoTitle ?? 'item'}" from your to-do list.';
    }
    final finalizedAction = action.copyWith(
      requiresConfirmation: false,
      reply: confirmedReply,
    );
    pendingConfirmation = null;
    replyText = confirmedReply;
    replyTimestamp = 'Just now';
    _applyAssistantAction(command, finalizedAction);
    notifyListeners();
  }

  void cancelPending() {
    pendingConfirmation = null;
    replyText = 'Cancelled. Nothing was changed.';
    replyTimestamp = 'Just now';
    orbState = OrbState.idle;
    notifyListeners();
  }

  void deleteHistoryEntry(String id) {
    history = history.where((item) => item.id != id).toList();
    notifyListeners();
    _saveAll();
  }

  void togglePermission(PermissionKey key) {
    permissions = {
      ...permissions,
      key: !(permissions[key] ?? false),
    };
    notifyListeners();
    _saveAll();
  }

  void changeConfirmPolicy(ConfirmPolicyKey key, ConfirmPolicyValue value) {
    askBeforeDoing = {
      ...askBeforeDoing,
      key: value,
    };
    notifyListeners();
    _saveAll();
  }

  void toggleConnector(String id) {
    connectors = connectors.map((c) {
      if (c.id != id) return c;
      final nextConnected = !c.connected;
      if (nextConnected) {
        return c.copyWith(
          connected: true,
          accountLabel: id == 'google-calendar'
              ? 'Connected · Primary calendar synced'
              : 'Connected · Personal workspace synced',
        );
      }
      return c.copyWith(connected: false, clearAccountLabel: true);
    }).toList();
    notifyListeners();
    _saveAll();
  }

  void toggleTodo(String id) {
    todos = todos
        .map((t) => t.id == id ? t.copyWith(done: !t.done) : t)
        .toList();
    notifyListeners();
    _saveAll();
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    super.dispose();
  }
}
