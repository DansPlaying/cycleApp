List<DateTime> generateMonths({int pastMonths = 2, int futureMonths = 6}) {
  DateTime now = DateTime.now();
  List<DateTime> months = [];

  for (int i = -pastMonths; i <= futureMonths; i++) {
    months.add(DateTime(now.year, now.month + i, 1));
  }

  return months;
}