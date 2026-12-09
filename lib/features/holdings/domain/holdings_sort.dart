enum HoldingsSort {
  profitLoss('P&L'),
  symbol('Symbol'),
  currentValue('Current value');

  const HoldingsSort(this.label);

  final String label;
}
