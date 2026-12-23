// Imports the intl package.
// It provides international date and number formatting.
import 'package:intl/intl.dart';


// Creates a currency formatter for Indian currency (INR).
final currencyFormat = NumberFormat.currency(

  // Uses Indian number formatting conventions.
  locale: 'en_IN',

  // Displays the Indian Rupee symbol.
  symbol: '₹',

  // Displays exactly two digits after the decimal point.
  decimalDigits: 2,
);


// Function to convert a numeric value into formatted Indian currency.
// Accepts int, double or other num values.
String money(num value) => currencyFormat.format(value);


// Function to convert a DateTime value into a readable date and time.
String dateTime(DateTime value) =>

    // Format: day month year, hour:minute AM/PM.
    // Example: 22 Dec 2026, 04:30 PM
    DateFormat('dd MMM yyyy, hh:mm a').format(value);


// Function to check whether a given date is today's date.
bool isToday(DateTime value) {

  // Gets the current system date and time.
  final now = DateTime.now();

  // Compares year, month and day.
  // Returns true if all three values match.
  // Otherwise, returns false.
  return value.year == now.year &&
      value.month == now.month &&
      value.day == now.day;
}