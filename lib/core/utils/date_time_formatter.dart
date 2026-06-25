extension DateTimeFormatter on DateTime {
  int toUnix() {
    return this.millisecondsSinceEpoch ~/ 1000;
  }
}
