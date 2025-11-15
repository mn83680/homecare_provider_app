import 'package:flutter/material.dart';

class FiltersPanel extends StatelessWidget {
  const FiltersPanel({
    super.key,
    required this.serviceType,
    required this.scheduleType,
    required this.showNewOnly,
    required this.minBudget,
    required this.onApply,
    required this.onReset,
  });

  final ValueNotifier<String> serviceType;
  final ValueNotifier<String> scheduleType;
  final ValueNotifier<bool> showNewOnly;
  final ValueNotifier<double> minBudget;

  final VoidCallback onApply;
  final VoidCallback onReset;

  static const _serviceItems = <String>[
    'All Services', 'Cleaning', 'Plumbing'
  ];

  static const _scheduleItems = <String>[
    'Any Time', 'Morning', 'Afternoon', 'Evening'
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter Requests',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 24),

            const Text('Service Type'),
            const SizedBox(height: 8),
            ValueListenableBuilder<String>(
              valueListenable: serviceType,
              builder: (_, value, __) {
                final safe = _serviceItems.contains(value) ? value : 'All Services';
                return DropdownButtonFormField<String>(
                  value: safe,
                  items: _serviceItems
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => serviceType.value = v ?? 'All Services',
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                );
              },
            ),
            const SizedBox(height: 24),

            const Text('Schedule Type'),
            const SizedBox(height: 8),
            ValueListenableBuilder<String>(
              valueListenable: scheduleType,
              builder: (_, value, __) {
                final safe = _scheduleItems.contains(value) ? value : 'Any Time';
                return DropdownButtonFormField<String>(
                  value: safe,
                  items: _scheduleItems
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => scheduleType.value = v ?? 'Any Time',
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                );
              },
            ),
            const SizedBox(height: 24),

            const Text('Minimum Budget'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<double>(
                    valueListenable: minBudget,
                    builder: (_, value, __) => Slider(
                      value: value,
                      min: 0,
                      max: 1000,
                      divisions: 100,
                      label: '\$${value.toStringAsFixed(0)}+',
                      onChanged: (v) => minBudget.value = v,
                    ),
                  ),
                ),
                const Text('\$0+',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF7C3AED),
                    )),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable: showNewOnly,
                  builder: (_, value, __) => Checkbox(
                    value: value,
                    onChanged: (v) => showNewOnly.value = v ?? false,
                  ),
                ),
                const Text('Show new requests only'),
              ],
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: onReset,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF7C3AED)),
                ),
                child: const Text('Reset Filters',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF7C3AED),
                    )),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
