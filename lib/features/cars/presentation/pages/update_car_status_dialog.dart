import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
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
  late final TextEditingController _paidAmount;
  late final TextEditingController _maintenanceCost;
  late final TextEditingController _maintenanceDays;
  late final TextEditingController _maintenanceNote;
  String _paymentMethod = 'cash';
  String _maintenancePaymentMethod = 'cash';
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
    _paidAmount = TextEditingController();
    _maintenanceCost = TextEditingController();
    _maintenanceDays = TextEditingController();
    _maintenanceNote = TextEditingController();
  }

  @override
  void dispose() {
    _renter.dispose();
    _days.dispose();
    _paidAmount.dispose();
    _maintenanceCost.dispose();
    _maintenanceDays.dispose();
    _maintenanceNote.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.saveStatus),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<CarRentalStatus>(
                initialValue: _status,
                decoration: InputDecoration(labelText: l10n.status),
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
                            child: Text(_statusLabel(l10n, status)),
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
                  decoration: InputDecoration(
                    labelText: l10n.rentedBy,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.renterNameRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _days,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.rentalDurationDays,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final days = int.tryParse(value?.trim() ?? '');
                    return days == null || days < 1 ? l10n.atLeastOneDay : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _paidAmount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.amountReceived,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final amount = num.tryParse(value?.trim() ?? '');
                    return amount == null || amount < 0
                        ? l10n.paidAmountRequired
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _paymentMethod,
                  decoration: InputDecoration(
                    labelText: l10n.paymentMethod,
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(value: 'cash', child: Text(l10n.cash)),
                    DropdownMenuItem(
                      value: 'instapay',
                      child: Text(l10n.instapay),
                    ),
                    DropdownMenuItem(
                      value: 'mobile_wallet',
                      child: Text(l10n.wallet),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _paymentMethod = value);
                  },
                ),
              ],
              if (_status == CarRentalStatus.maintenance) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _maintenanceCost,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.maintenanceCost,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (_status != CarRentalStatus.maintenance) return null;
                    final amount = num.tryParse(value?.trim() ?? '');
                    return amount == null || amount < 0
                        ? l10n.maintenanceCostRequired
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _maintenanceDays,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.expectedMaintenanceDuration,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (_status != CarRentalStatus.maintenance) return null;
                    final days = int.tryParse(value?.trim() ?? '');
                    return days == null || days < 1 ? l10n.atLeastOneDay : null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _maintenancePaymentMethod,
                  decoration: InputDecoration(
                    labelText: l10n.paymentMethod,
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(value: 'cash', child: Text(l10n.cash)),
                    DropdownMenuItem(
                      value: 'instapay',
                      child: Text(l10n.instapay),
                    ),
                    DropdownMenuItem(
                      value: 'mobile_wallet',
                      child: Text(l10n.wallet),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _maintenancePaymentMethod = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _maintenanceNote,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: l10n.maintenanceDetails,
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.saveStatus)),
      ],
    );
  }

  void _save() {
    if ((_status == CarRentalStatus.rented ||
            _status == CarRentalStatus.maintenance) &&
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
      'rentalDays': _status == CarRentalStatus.rented ? days : null,
      'rentalPaidAmount': _status == CarRentalStatus.rented
          ? num.parse(_paidAmount.text.trim())
          : null,
      'rentalPaymentMethod': _status == CarRentalStatus.rented
          ? _paymentMethod
          : null,
      'maintenanceCostAmount': _status == CarRentalStatus.maintenance
          ? num.parse(_maintenanceCost.text.trim())
          : null,
      'maintenanceDays': _status == CarRentalStatus.maintenance
          ? int.parse(_maintenanceDays.text.trim())
          : null,
      'maintenancePaymentMethod': _status == CarRentalStatus.maintenance
          ? _maintenancePaymentMethod
          : null,
      'maintenanceNote': _status == CarRentalStatus.maintenance
          ? _maintenanceNote.text.trim()
          : null,
    });
  }

  String _statusLabel(AppLocalizations l10n, CarRentalStatus status) =>
      switch (status) {
        CarRentalStatus.available => l10n.available,
        CarRentalStatus.rented => l10n.rented,
        CarRentalStatus.maintenance => l10n.maintenanceStatus,
      };
}
