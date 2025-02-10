import 'package:intl/intl.dart';

final longDayDateFormat = DateFormat("EEE, MMM d, yyyy");
final shortDateFormat = DateFormat("dd EEE - hh:mm a");

final shortOnlyDateFormat = DateFormat("dd/MM/yyyy");

final timeFormat = DateFormat("hh:mma");

String fromMillisecondsToTimeString(double miliseconds) {
  final date = DateTime.fromMillisecondsSinceEpoch(miliseconds.toInt());

  return timeFormat.format(date);
}

String fromMillisecondsToDateString(double miliseconds) {
  final date = DateTime.fromMillisecondsSinceEpoch(miliseconds.toInt());

  return shortOnlyDateFormat.format(date);
}
