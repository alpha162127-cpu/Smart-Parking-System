import '../config/app_env.dart';

/// Centralized currency formatting helper so currency symbols are not hardcoded across screens.
class CurrencyFormatter {
  const CurrencyFormatter._();

  static String formatWhole(
    num amount, {
    String? symbol,
  }) {
    final activeSymbol = symbol ?? AppEnv.currencySymbol;
    return '$activeSymbol${amount.round()}';
  }

  static String formatHourly(
    num rate, {
    String? symbol,
  }) {
    return '${formatWhole(rate, symbol: symbol)}/hr';
  }
}
