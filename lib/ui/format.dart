import 'package:intl/intl.dart';

import '../config.dart';

final _vnd = NumberFormat('#,###', 'vi_VN');
final _day = DateFormat('dd/MM/yyyy', 'vi_VN');
final _dayTime = DateFormat('dd/MM/yyyy HH:mm', 'vi_VN');
final _month = DateFormat('MMMM yyyy', 'vi_VN');

String formatMoney(num value, {bool withSuffix = true}) {
  final text = _vnd.format(value.round());
  return withSuffix ? '$text $kCurrencySuffix' : text;
}

String formatDate(DateTime value) => _day.format(value);
String formatDateTime(DateTime value) => _dayTime.format(value);
String formatMonth(DateTime value) => _month.format(value);
