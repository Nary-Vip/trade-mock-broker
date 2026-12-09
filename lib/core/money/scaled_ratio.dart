/// Rounds `amount * multiplier / divisor` to the nearest integer, with ties
/// away from zero. The multiplier must be nonnegative and the divisor positive.
int roundScaledRatio(int amount, int multiplier, int divisor) {
  if (amount == 0 || multiplier == 0) return 0;

  const maxInt = 0x7fffffffffffffff;
  final half = divisor ~/ 2;
  final maxMagnitude = (maxInt - half) ~/ multiplier;
  if (amount >= -maxMagnitude && amount <= maxMagnitude) {
    final magnitude = (amount.abs() * multiplier + half) ~/ divisor;
    return amount < 0 ? -magnitude : magnitude;
  }

  final scaled = BigInt.from(amount).abs() * BigInt.from(multiplier);
  final magnitude = (scaled + BigInt.from(half)) ~/ BigInt.from(divisor);
  return (amount < 0 ? -magnitude : magnitude).toInt();
}
