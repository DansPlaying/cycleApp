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

List<String> getCurrentAndNextPeriod(){
  DateTime now = DateTime.now();
  DateTime nextMonth = DateTime(now.year, now.month + 1, now.day);

  String currentMonth = DateFormat('MMMM', 'es').format(now);
  String nextMonthName = DateFormat('MMMM', 'es').format(nextMonth);
  currentMonth = currentMonth[0].toUpperCase() + currentMonth.substring(1);
  nextMonthName = nextMonthName[0].toUpperCase() + nextMonthName.substring(1);


  return [
    '$currentMonth ${now.day}',
    '$nextMonthName ${now.day}'
  ];
}

String getCurrentDay(){
  DateTime now = DateTime.now();
  String currentMonth = DateFormat('MMMM', 'es').format(now);

  return '${now.day} de $currentMonth';
}
