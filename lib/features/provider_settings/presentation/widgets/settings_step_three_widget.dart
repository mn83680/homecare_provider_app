// lib/features/provider_settings/presentation/widgets/settings_step_three_widget.dart

import 'package:flutter/material.dart';

class SettingsStepThreeWidget extends StatefulWidget {
  final Map<String, dynamic> initialData;
  final Function(Map<String, dynamic> data) onNext;
  final VoidCallback onBack;

  const SettingsStepThreeWidget({
    super.key,
    required this.initialData,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<SettingsStepThreeWidget> createState() =>
      _SettingsStepThreeWidgetState();
}

class _SettingsStepThreeWidgetState extends State<SettingsStepThreeWidget> {
  final Map<String, bool> _daysEnabled = {
    "Monday": true,
    "Tuesday": true,
    "Wednesday": true,
    "Thursday": true,
    "Friday": false,
    "Saturday": true,
    "Sunday": true,
  };

  final Map<String, TimeOfDay> _fromTimes = {};
  final Map<String, TimeOfDay> _toTimes = {};

  @override
  void initState() {
    super.initState();
    // تحميل بيانات أولية
    for (var day in _daysEnabled.keys) {
      _fromTimes[day] = const TimeOfDay(hour: 9, minute: 0);
      _toTimes[day] = const TimeOfDay(hour: 17, minute: 0);
    }
  }

  Future<void> _pickTime(
      BuildContext context, String day, bool isFrom) async {
    final initialTime =
    isFrom ? _fromTimes[day]! : _toTimes[day]!;
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _fromTimes[day] = picked;
        } else {
          _toTimes[day] = picked;
        }
      });
    }
  }

  void _submitForm() {
    final availability = _daysEnabled.map((day, enabled) {
      return MapEntry(day, {
        "enabled": enabled,
        "from": _fromTimes[day]!.format(context),
        "to": _toTimes[day]!.format(context),
      });
    });

    widget.onNext({"availability": availability});
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Availability",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 20),

          // ✅ جدول الأيام
          ..._daysEnabled.keys.map((day) {
            final enabled = _daysEnabled[day]!;
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: enabled,
                      title: Text(day,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600)),
                      onChanged: (val) {
                        setState(() {
                          _daysEnabled[day] = val ?? false;
                        });
                      },
                    ),
                    if (enabled) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTimeField(
                              label: "From",
                              time: _fromTimes[day]!,
                              onTap: () => _pickTime(context, day, true),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTimeField(
                              label: "To",
                              time: _toTimes[day]!,
                              onTap: () => _pickTime(context, day, false),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 20),

          // ✅ زر التحديث
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6)),
              ),
              child: const Text(
                "Update Availability",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTimeField({
    required String label,
    required TimeOfDay time,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AbsorbPointer(
        child: TextFormField(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: const Icon(Icons.access_time),
            border: const OutlineInputBorder(),
          ),
          controller: TextEditingController(text: time.format(context)),
        ),
      ),
    );
  }
}
