import 'package:intl/intl.dart';

class Helpers {
  static String formatTimestamp(DateTime dateTime) {
    return DateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'").format(dateTime.toUtc());
  }

  static String getTodayFormattedDate() {
    return DateFormat("MMM dd").format(DateTime.now());
  }

  static String generateRefId() {
    return '12fakcjnkajc12';
  }
}
