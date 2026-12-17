import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'net.dart';

class Currency {
  const Currency(this.code, this.name, this.flag);

  final String code;
  final String name;
  final String flag;
}

const currencies = <Currency>[
  Currency('PKR', 'Pakistani rupee', '🇵🇰'),
  Currency('USD', 'US dollar', '🇺🇸'),
  Currency('AED', 'UAE dirham', '🇦🇪'),
  Currency('SAR', 'Saudi riyal', '🇸🇦'),
  Currency('GBP', 'British pound', '🇬🇧'),
  Currency('EUR', 'Euro', '🇪🇺'),
  Currency('QAR', 'Qatari riyal', '🇶🇦'),
  Currency('KWD', 'Kuwaiti dinar', '🇰🇼'),
  Currency('OMR', 'Omani rial', '🇴🇲'),
  Currency('BHD', 'Bahraini dinar', '🇧🇭'),
  Currency('CAD', 'Canadian dollar', '🇨🇦'),
  Currency('AUD', 'Australian dollar', '🇦🇺'),
  Currency('CNY', 'Chinese yuan', '🇨🇳'),
  Currency('JPY', 'Japanese yen', '🇯🇵'),
  Currency('INR', 'Indian rupee', '🇮🇳'),
  Currency('AFN', 'Afghan afghani', '🇦🇫'),
  Currency('IRR', 'Iranian rial', '🇮🇷'),
  Currency('BDT', 'Bangladeshi taka', '🇧🇩'),
  Currency('LKR', 'Sri Lankan rupee', '🇱🇰'),
  Currency('TRY', 'Turkish lira', '🇹🇷'),
  Currency('MYR', 'Malaysian ringgit', '🇲🇾'),
  Currency('SGD', 'Singapore dollar', '🇸🇬'),
  Currency('CHF', 'Swiss franc', '🇨🇭'),
  Currency('SEK', 'Swedish krona', '🇸🇪'),
  Currency('NOK', 'Norwegian krone', '🇳🇴'),
  Currency('NZD', 'New Zealand dollar', '🇳🇿'),
  Currency('ZAR', 'South African rand', '🇿🇦'),
  Currency('HKD', 'Hong Kong dollar', '🇭🇰'),
  Currency('KRW', 'South Korean won', '🇰🇷'),
  Currency('THB', 'Thai baht', '🇹🇭'),
  Currency('IDR', 'Indonesian rupiah', '🇮🇩'),
  Currency('EGP', 'Egyptian pound', '🇪🇬'),
  Currency('RUB', 'Russian ruble', '🇷🇺'),
  Currency('BRL', 'Brazilian real', '🇧🇷'),
];

Currency currencyFor(String code) =>
    currencies.firstWhere((c) => c.code == code, orElse: () => currencies[0]);

/// Converts [amount] using rates that share one base currency.
double? convertCurrency(
  double amount,
  String from,
  String to,
  Map<String, double> rates,
) {
  final fromRate = rates[from];
  final toRate = rates[to];
  if (fromRate == null || toRate == null || fromRate == 0) {
    return null;
  }
  return amount / fromRate * toRate;
}

/// Exchange rates, downloaded once a day and kept for offline use.
class CurrencyRates extends ChangeNotifier {
  CurrencyRates(this._prefs, this._fetch) {
    final saved = _prefs.getString('rates');
    if (saved != null) {
      final json = jsonDecode(saved) as Map<String, dynamic>;
      rates = (json['rates'] as Map<String, dynamic>).map(
        (code, value) => MapEntry(code, (value as num).toDouble()),
      );
      updated = DateTime.fromMillisecondsSinceEpoch(json['at'] as int);
    }
    from = _prefs.getString('currencyFrom') ?? 'USD';
    to = _prefs.getString('currencyTo') ?? 'PKR';
    amount = _prefs.getString('currencyAmount') ?? '1';
  }

  static final source = Uri.parse('https://open.er-api.com/v6/latest/USD');

  final SharedPreferences _prefs;
  final JsonFetcher _fetch;

  Map<String, double> rates = {};
  DateTime? updated;
  bool loading = false;
  String? error;

  late String from;
  late String to;
  late String amount;

  bool get isStale =>
      updated == null || DateTime.now().difference(updated!).inHours >= 6;

  /// Downloads fresh rates unless [force] is false and they are recent.
  Future<void> refresh({bool force = false}) async {
    if (loading || (!force && !isStale)) {
      return;
    }
    loading = true;
    error = null;
    notifyListeners();
    try {
      final json = await _fetch(source);
      if (json['result'] != 'success') {
        throw const FormatException('Rates unavailable');
      }
      rates = (json['rates'] as Map<String, dynamic>).map(
        (code, value) => MapEntry(code, (value as num).toDouble()),
      );
      final seconds = json['time_last_update_unix'] as int?;
      updated = seconds == null
          ? DateTime.now()
          : DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
      _prefs.setString(
        'rates',
        jsonEncode({'rates': rates, 'at': updated!.millisecondsSinceEpoch}),
      );
    } catch (_) {
      error = rates.isEmpty
          ? 'Couldn\'t load rates. Check your internet and try again.'
          : 'Offline — showing saved rates.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void setFrom(String code) {
    from = code;
    _prefs.setString('currencyFrom', code);
    notifyListeners();
  }

  void setTo(String code) {
    to = code;
    _prefs.setString('currencyTo', code);
    notifyListeners();
  }

  void swap() {
    final previous = from;
    setFrom(to);
    setTo(previous);
  }

  void setAmount(String text) {
    amount = text;
    _prefs.setString('currencyAmount', text);
    notifyListeners();
  }
}
