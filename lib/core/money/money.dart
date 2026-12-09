final class Money implements Comparable<Money> {
  const Money(this.paise);

  factory Money.fromRupees(String rupees) {
    final match = _rupeesPattern.firstMatch(rupees);
    if (match == null) {
      throw FormatException(
        'Expected an amount with up to two decimal places',
        rupees,
      );
    }

    final sign = match.group(1)!;
    final whole = match.group(2)!;
    final fraction = (match.group(3) ?? '').padRight(2, '0');
    final paise = int.tryParse('$sign$whole$fraction');
    if (paise == null) {
      throw FormatException('Amount is out of range', rupees);
    }
    return Money(paise);
  }

  static final _rupeesPattern = RegExp(r'^([+-]?)([0-9]+)(?:\.([0-9]{1,2}))?$');

  final int paise;

  bool get isNegative => paise < 0;

  Money operator +(Money other) => Money(paise + other.paise);
  Money operator -(Money other) => Money(paise - other.paise);
  Money operator *(int quantity) => Money(paise * quantity);

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  bool operator ==(Object other) => other is Money && paise == other.paise;

  @override
  int get hashCode => paise.hashCode;
}
