import 'package:intl/intl.dart';

class DateUtilsX {
  DateUtilsX._();

  static final _date = DateFormat.yMMMd();
  static final _month = DateFormat.yMMM();

  static String formatDate(DateTime date) => _date.format(date);
  static String formatMonth(DateTime date) => _month.format(date);
}

