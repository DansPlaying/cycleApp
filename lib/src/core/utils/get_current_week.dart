import 'package:intl/intl.dart';

class CurrentWeekDays {
  final String name;
  final String number;

  const CurrentWeekDays({
    required this.number,
    required this.name,
  });
}

List<CurrentWeekDays> getCurrentWeekDays() {
  DateTime now = DateTime.now();
  int currentWeekday = now.weekday;
  DateTime startOfWeek = now.subtract(Duration(days: currentWeekday - 1));

  List<CurrentWeekDays> weekDays = List.generate(7, (index) {
    DateTime day = startOfWeek.add(Duration(days: index));
    return CurrentWeekDays(
      number: day.day.toString(),
      name: DateFormat('E', 'es_ES').format(day),
    );
  });

  return weekDays;
}

List<String> getCurrentAndNextPeriod() {
  DateTime now = DateTime.now();
  DateTime nextMonth = DateTime(now.year, now.month + 1, now.day);

  String currentMonth = parsedMonth(now);
  String nextMonthName = parsedMonth(nextMonth);

  return ['$currentMonth ${now.day}', '$nextMonthName ${now.day}'];
}

String getDay(DateTime date) {
  String currentMonth = parsedMonth(date);

  return '${date.day} de $currentMonth';
}

String parsedMonth(DateTime date) {
  String parsed = DateFormat('MMMM', 'es').format(date);
  return parsed[0].toUpperCase() + parsed.substring(1);
}
