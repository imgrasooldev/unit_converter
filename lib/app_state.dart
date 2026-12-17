import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'currency.dart';
import 'expression.dart';
import 'net.dart';
import 'units.dart';
import 'update.dart';
import 'weather.dart';

/// A saved pair of units, such as Meter → Foot.
class Favorite {
  const Favorite(this.category, this.from, this.to);

  factory Favorite.decode(String text) {
    final parts = text.split('|');
    return Favorite(parts[0], parts[1], parts[2]);
  }

  final String category;
  final String from;
  final String to;

  String encode() => '$category|$from|$to';

  @override
  bool operator ==(Object other) =>
      other is Favorite &&
      other.category == category &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(category, from, to);
}

/// One finished conversion, shown in the history list.
class HistoryEntry {
  const HistoryEntry({
    required this.category,
    required this.from,
    required this.to,
    required this.input,
    required this.time,
  });

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
    category: json['c'] as String,
    from: json['f'] as String,
    to: json['t'] as String,
    input: json['i'] as String,
    time: DateTime.fromMillisecondsSinceEpoch(json['at'] as int),
  );

  final String category;
  final String from;
  final String to;
  final String input;
  final DateTime time;

  Map<String, dynamic> toJson() => {
    'c': category,
    'f': from,
    't': to,
    'i': input,
    'at': time.millisecondsSinceEpoch,
  };
}

/// App-wide state: the converter, favorites, history and settings.
///
/// Everything is kept on the phone only, in shared preferences.
class AppState extends ChangeNotifier {
  AppState(this._prefs, {JsonFetcher fetcher = fetchJson})
    : currency = CurrencyRates(_prefs, fetcher),
      weather = WeatherStore(_prefs, fetcher),
      updates = UpdateChecker(_prefs, fetcher) {
    _load();
  }

  final CurrencyRates currency;
  final WeatherStore weather;
  final UpdateChecker updates;

  static const maxHistory = 100;

  final SharedPreferences _prefs;

  int tabIndex = 0;

  /// Whether the converter keypad is showing.
  bool keypadOpen = true;

  ThemeMode themeMode = ThemeMode.system;

  /// Decimal places for results; null shows up to 10 significant digits.
  int? decimals;
  bool grouping = true;
  bool haptics = true;

  late Category category;
  late Unit from;
  late Unit to;
  String input = '1';

  /// Whether the user changed the conversion since it was last saved to
  /// history or opened.
  bool _touched = false;

  final List<Favorite> favorites = [];
  final List<HistoryEntry> history = [];

  double? get value => evaluateExpression(input);

  double? get result {
    final value = this.value;
    return value == null ? null : convert(value, from, to);
  }

  /// Formats [number] with the user's decimal and grouping settings.
  String format(double? number) => number == null
      ? '—'
      : formatNumber(number, decimals: decimals, grouping: grouping);

  String resultFor(Unit unit) {
    final value = this.value;
    return value == null ? '—' : format(convert(value, from, unit));
  }

  /// The input value and its converted result for a saved conversion.
  static (double?, double?) preview(String input, Unit from, Unit to) {
    final value = evaluateExpression(input);
    return (value, value == null ? null : convert(value, from, to));
  }

  Favorite get currentPair => Favorite(category.name, from.name, to.name);

  bool get isFavorite => favorites.contains(currentPair);

  void _load() {
    themeMode = ThemeMode.values[_prefs.getInt('themeMode') ?? 0];
    final savedDecimals = _prefs.getInt('decimals') ?? -1;
    decimals = savedDecimals < 0 ? null : savedDecimals;
    grouping = _prefs.getBool('grouping') ?? true;
    haptics = _prefs.getBool('haptics') ?? true;

    favorites.addAll(
      (_prefs.getStringList('favorites') ?? []).map(Favorite.decode),
    );
    for (final text in _prefs.getStringList('history') ?? <String>[]) {
      history.add(
        HistoryEntry.fromJson(jsonDecode(text) as Map<String, dynamic>),
      );
    }

    _applyCategory(categoryNamed(_prefs.getString('category') ?? 'Length'));
    from = unitNamed(category, _prefs.getString('from') ?? '') ?? from;
    to = unitNamed(category, _prefs.getString('to') ?? '') ?? to;
    input = _prefs.getString('input') ?? '1';
  }

  void _applyCategory(Category next) {
    category = next;
    from = next.units[next.defaultFrom];
    to = next.units[next.defaultTo];
  }

  void _saveConverter() {
    _prefs.setString('category', category.name);
    _prefs.setString('from', from.name);
    _prefs.setString('to', to.name);
    _prefs.setString('input', input);
  }

  void _changed({bool touched = true}) {
    _touched = touched;
    _saveConverter();
    notifyListeners();
  }

  void tap() {
    if (haptics) {
      HapticFeedback.selectionClick();
    }
  }

  void toggleKeypad() {
    keypadOpen = !keypadOpen;
    notifyListeners();
  }

  void selectTab(int index) {
    commitHistory();
    tabIndex = index;
    notifyListeners();
  }

  void selectCategory(Category next) {
    if (next == category) {
      return;
    }
    commitHistory();
    _applyCategory(next);
    _changed(touched: false);
  }

  void setFrom(Unit unit) {
    commitHistory();
    from = unit;
    _changed();
  }

  void setTo(Unit unit) {
    commitHistory();
    to = unit;
    _changed();
  }

  void swap() {
    commitHistory();
    final previous = from;
    from = to;
    to = previous;
    _changed();
  }

  /// Opens a conversion from search, favorites or history.
  void open(
    String categoryName, {
    String? fromName,
    String? toName,
    String? withInput,
  }) {
    commitHistory();
    _applyCategory(categoryNamed(categoryName));
    from = unitNamed(category, fromName ?? '') ?? from;
    to = unitNamed(category, toName ?? '') ?? to;
    if (from == to) {
      to = category.units.firstWhere((u) => u != from);
    }
    if (withInput != null) {
      input = withInput;
    }
    tabIndex = 0;
    _changed(touched: false);
  }

  /// Handles a key from the converter keypad.
  void press(String key) {
    if (key == '()') {
      final open = '('.allMatches(input).length;
      final closed = ')'.allMatches(input).length;
      key = open > closed && RegExp(r'[0-9.)%]$').hasMatch(input) ? ')' : '(';
    }
    switch (key) {
      case 'C':
        input = '';
      case '⌫':
        input = input.isEmpty ? '' : input.substring(0, input.length - 1);
      case '.':
        final lastNumber = RegExp(r'[0-9.]*$').stringMatch(input) ?? '';
        if (!lastNumber.contains('.')) {
          input += lastNumber.isEmpty ? '0.' : '.';
        }
      case '+' || '−' || '×' || '÷':
        if (input.isEmpty || input.endsWith('(')) {
          if (key == '−') {
            input += key;
          }
        } else if ('+−×÷'.contains(input[input.length - 1])) {
          input = input.substring(0, input.length - 1) + key;
        } else {
          input += key;
        }
      case ')':
        final open = '('.allMatches(input).length;
        final closed = ')'.allMatches(input).length;
        if (open > closed && !'+−×÷('.contains(input[input.length - 1])) {
          input += key;
        }
      case '(':
        if (input == '0' || input.isEmpty) {
          input = key;
        } else if (RegExp(r'[0-9.)%]$').hasMatch(input)) {
          input += '×(';
        } else {
          input += key;
        }
      case '%':
        if (input.isNotEmpty && RegExp(r'[0-9)]$').hasMatch(input)) {
          input += key;
        }
      default:
        if (input == '0') {
          input = key;
        } else if (input.endsWith(')') || input.endsWith('%')) {
          input += '×$key';
        } else {
          input += key;
        }
    }
    _changed();
  }

  /// Replaces a calculation with its answer.
  void collapseInput() {
    final value = this.value;
    if (value != null && isCalculation(input)) {
      input = formatNumber(value);
      _changed();
    }
  }

  void toggleFavorite() {
    final pair = currentPair;
    if (!favorites.remove(pair)) {
      favorites.insert(0, pair);
    }
    _saveFavorites();
    notifyListeners();
  }

  void removeFavorite(Favorite favorite) {
    favorites.remove(favorite);
    _saveFavorites();
    notifyListeners();
  }

  void _saveFavorites() => _prefs.setStringList(
    'favorites',
    favorites.map((f) => f.encode()).toList(),
  );

  /// Adds the current conversion to history if it is new.
  void commitHistory() {
    if (!_touched || value == null || input.isEmpty) {
      return;
    }
    _touched = false;
    final entry = HistoryEntry(
      category: category.name,
      from: from.name,
      to: to.name,
      input: input,
      time: DateTime.now(),
    );
    if (history.isNotEmpty) {
      final last = history.first;
      if (last.category == entry.category &&
          last.from == entry.from &&
          last.to == entry.to &&
          last.input == entry.input) {
        return;
      }
    }
    history.insert(0, entry);
    if (history.length > maxHistory) {
      history.removeLast();
    }
    _saveHistory();
  }

  void removeHistory(HistoryEntry entry) {
    history.remove(entry);
    _saveHistory();
    notifyListeners();
  }

  void clearHistory() {
    history.clear();
    _saveHistory();
    notifyListeners();
  }

  void _saveHistory() => _prefs.setStringList(
    'history',
    history.map((e) => jsonEncode(e.toJson())).toList(),
  );

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    _prefs.setInt('themeMode', mode.index);
    notifyListeners();
  }

  void setDecimals(int? places) {
    decimals = places;
    _prefs.setInt('decimals', places ?? -1);
    notifyListeners();
  }

  void setGrouping(bool enabled) {
    grouping = enabled;
    _prefs.setBool('grouping', enabled);
    notifyListeners();
  }

  void setHaptics(bool enabled) {
    haptics = enabled;
    _prefs.setBool('haptics', enabled);
    notifyListeners();
  }
}

/// Gives every widget below it access to the [AppState].
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
