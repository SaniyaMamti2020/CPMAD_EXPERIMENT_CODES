import 'package:intl/intl.dart';

final currencyFormat = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
);

String money(num value) => currencyFormat.format(value);
String dateTime(DateTime value) => DateFormat('dd MMM yyyy, hh:mm a').format(value);

bool isToday(DateTime value) {
  final now = DateTime.now();
  return value.year == now.year && value.month == now.month && value.day == now.day;
}