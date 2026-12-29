/// The time of the backend that the journeys run against, which is the real
/// one: its "today" decides whose birthday it is and what is up to date.
abstract final class E2eClock {
  static DateTime now() => DateTime.now();
}
