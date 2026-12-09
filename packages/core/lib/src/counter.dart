/// Immutable counter value.
class Counter {
  const Counter([this.value = 0]);

  final int value;

  Counter increment() => Counter(value + 1);
}
