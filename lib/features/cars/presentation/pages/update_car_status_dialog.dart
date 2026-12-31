import 'package:material_ui/material_ui.dart';

import '../../domain/entities/car.dart';

class UpdateCarStatusDialog extends StatefulWidget {
  const UpdateCarStatusDialog({
    required this.car,
    this.canSetMaintenance = false,
    super.key,
  });

  final Car car;
  final bool canSetMaintenance;

  @override
  State<UpdateCarStatusDialog> createState() => _UpdateCarStatusDialogState();
}

class _UpdateCarStatusDialogState extends State<UpdateCarStatusDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _renter;
  late final TextEditingController _days;
  late CarRentalStatus _status;

  @override
  void initState() {
    super.initState();
    _status = widget.car.status;
    _renter = TextEditingController(text: widget.car.currentRenter ?? '');
    final remainingDays = widget.car.rentalEndsAt
        ?.difference(DateTime.now())
        .inDays;
    _days = TextEditingController(
      text: remainingDays != null && remainingDays > 0
          ? remainingDays.toString()
          : '',
    );
  }

  @override
  void dispose() {
    _renter.dispose();
    _days.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Update rental status'),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<CarRentalStatus>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items:
                  (widget.canSetMaintenance
                          ? CarRentalStatus.values
                          : const [
                              CarRentalStatus.available,
                              CarRentalStatus.rented,
                            ])
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(_statusLabel(status)),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            if (_status == CarRentalStatus.rented) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _renter,
                decoration: const InputDecoration(
                  labelText: 'Rented by',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the renter name'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _days,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Rental duration (days)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final days = int.tryParse(value?.trim() ?? '');
                  return days == null || days < 1
                      ? 'Enter at least 1 day'
                      : null;
                },
              ),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save status')),
    ],
  );

  void _save() {
    if (_status == CarRentalStatus.rented &&
        !_formKey.currentState!.validate()) {
      return;
    }
    final days = int.tryParse(_days.text.trim());
    Navigator.pop(context, {
      'status': _status,
      'currentRenter': _status == CarRentalStatus.rented
          ? _renter.text.trim()
          : null,
      'rentalEndsAt': _status == CarRentalStatus.rented && days != null
          ? DateTime.now().add(Duration(days: days))
          : null,
    });
  }

  String _statusLabel(CarRentalStatus status) => switch (status) {
    CarRentalStatus.available => 'Available',
    CarRentalStatus.rented => 'Rented',
    CarRentalStatus.maintenance => 'Maintenance',
  };
}
