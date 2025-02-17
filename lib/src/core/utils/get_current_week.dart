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
