import 'package:material_ui/material_ui.dart';

import '../../../cars/domain/entities/car.dart';

class AddBookingDialog extends StatefulWidget {
  const AddBookingDialog({required this.availableCars, super.key});

  final List<Car> availableCars;

  @override
  State<AddBookingDialog> createState() => _AddBookingDialogState();
}

class _AddBookingDialogState extends State<AddBookingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _customerName = TextEditingController();
  final _customerPhone = TextEditingController();
  final _rentalDays = TextEditingController(text: '1');
  late DateTime _pickupAt;
  String? _selectedCarId;
  CarDriverOption _rentalType = CarDriverOption.withoutDriver;
  bool _weddingBooking = false;

  List<Car> get _matchingCars => widget.availableCars
      .where((car) => !_weddingBooking || car.isWeddingCar)
      .toList(growable: false);

  Car? get _selectedCar {
    for (final car in _matchingCars) {
      if (car.id == _selectedCarId) return car;
    }
    return _matchingCars.isEmpty ? null : _matchingCars.first;
  }

  @override
  void initState() {
    super.initState();
    _pickupAt = DateTime.now().add(const Duration(hours: 1));
    _selectedCarId = widget.availableCars.firstOrNull?.id;
    final selected = _selectedCar;
    if (selected != null) _rentalType = _defaultRentalType(selected);
  }

  @override
  void dispose() {
    _customerName.dispose();
    _customerPhone.dispose();
    _rentalDays.dispose();
    super.dispose();
  }

  Future<void> _choosePickup() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _pickupAt,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_pickupAt),
    );
    if (time == null || !mounted) return;
    setState(() {
      _pickupAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final cars = _matchingCars;
    final selected = _selectedCar;
    final rentalDays = int.tryParse(_rentalDays.text.trim()) ?? 0;
    return AlertDialog(
      title: const Text('Add booking'),
      content: SizedBox(
        width: 540,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _customerName,
                  decoration: const InputDecoration(
                    labelText: 'Customer name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter the customer name'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _customerPhone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Customer phone (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _choosePickup,
                  icon: const Icon(Icons.event_outlined),
                  label: Text('Pickup: ${_formatDateTime(_pickupAt)}'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _rentalDays,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Rental duration (days)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (value) {
                    final days = int.tryParse(value?.trim() ?? '');
                    return days == null || days < 1
                        ? 'Enter at least 1 day'
                        : null;
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Wedding booking'),
                  subtitle: const Text('Only wedding cars will be listed.'),
                  value: _weddingBooking,
                  onChanged: (value) {
                    setState(() {
                      _weddingBooking = value;
                      final matches = _matchingCars;
                      if (!matches.any((car) => car.id == _selectedCarId)) {
                        _selectedCarId = matches.firstOrNull?.id;
                      }
                      final car = _selectedCar;
                      if (car != null) _rentalType = _defaultRentalType(car);
                    });
                  },
                ),
                if (cars.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No available cars match this booking. Add a car or choose a different booking type.',
                      style: TextStyle(color: Color(0xFFB42318)),
                    ),
                  )
                else ...[
                  DropdownButtonFormField<String>(
                    initialValue: selected?.id,
                    decoration: const InputDecoration(
                      labelText: 'Car / vehicle type',
                      border: OutlineInputBorder(),
                    ),
                    items: cars
                        .map(
                          (car) => DropdownMenuItem(
                            value: car.id,
                            child: Text(
                              '${car.name} · ${car.category} · ${car.plate}',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (id) {
                      if (id == null) return;
                      setState(() {
                        _selectedCarId = id;
                        final car = _selectedCar;
                        if (car != null) _rentalType = _defaultRentalType(car);
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<CarDriverOption>(
                    initialValue: _rentalType,
                    decoration: const InputDecoration(
                      labelText: 'Driver option',
                      border: OutlineInputBorder(),
                    ),
                    items: _driverOptions(selected!)
                        .map(
                          (option) => DropdownMenuItem(
                            value: option,
                            child: Text(_driverLabel(option)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _rentalType = value);
                    },
                  ),
                  if (rentalDays > 0) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Estimated total: ${selected.dailyRate * rentalDays} (${selected.dailyRate} per day)',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: selected == null ? null : _save,
          child: const Text('Add booking'),
        ),
      ],
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final car = _selectedCar;
    if (car == null) return;
    Navigator.pop(context, {
      'customerName': _customerName.text.trim(),
      'customerPhone': _customerPhone.text.trim(),
      'carId': car.id,
      'pickupAt': _pickupAt,
      'rentalDays': int.parse(_rentalDays.text.trim()),
      'rentalType': _rentalType,
      'isWeddingBooking': _weddingBooking,
    });
  }

  List<CarDriverOption> _driverOptions(Car car) => switch (car.driverOption) {
    CarDriverOption.withoutDriver => [CarDriverOption.withoutDriver],
    CarDriverOption.withDriver => [CarDriverOption.withDriver],
    CarDriverOption.both => CarDriverOption.values,
  };

  CarDriverOption _defaultRentalType(Car car) => switch (car.driverOption) {
    CarDriverOption.withDriver => CarDriverOption.withDriver,
    CarDriverOption.withoutDriver ||
    CarDriverOption.both => CarDriverOption.withoutDriver,
  };

  String _driverLabel(CarDriverOption option) => switch (option) {
    CarDriverOption.withoutDriver => 'Without driver',
    CarDriverOption.withDriver => 'With driver',
    CarDriverOption.both => 'With or without driver',
  };

  String _formatDateTime(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}  ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
}
