import 'package:material_ui/material_ui.dart';

import '../../../core/market/stock_catalog.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/section_header.dart';

class StockPickerSheet extends StatefulWidget {
  const StockPickerSheet({required this.existingSymbols, super.key});

  final Set<String> existingSymbols;

  @override
  State<StockPickerSheet> createState() => _StockPickerSheetState();
}

class _StockPickerSheetState extends State<StockPickerSheet> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    heightFactor: 0.8,
    child: SafeArea(
      top: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: SectionHeader('Add stocks'),
          ),
          const SizedBox(height: AppSpacing.small),
          Expanded(
            child: ListView.builder(
              itemCount: StockCatalog.all.length,
              itemBuilder: (context, index) {
                final symbol = StockCatalog.all[index].symbol;
                final alreadyAdded = widget.existingSymbols.contains(symbol);
                return CheckboxListTile(
                  title: Text(symbol),
                  subtitle: alreadyAdded ? const Text('Already added') : null,
                  value: alreadyAdded || _selected.contains(symbol),
                  onChanged: alreadyAdded
                      ? null
                      : (checked) => setState(() {
                          if (checked == true) {
                            _selected.add(symbol);
                          } else {
                            _selected.remove(symbol);
                          }
                        }),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: AppButton(
              label: 'Add selected',
              onPressed: _selected.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(Set<String>.of(_selected)),
            ),
          ),
        ],
      ),
    ),
  );
}
