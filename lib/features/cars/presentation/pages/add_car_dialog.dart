import 'package:material_ui/material_ui.dart';

import '../../data/services/cloudinary_image_uploader.dart';
import '../../domain/entities/car.dart';
import '../widgets/car_image_picker.dart';

class AddCarDialog extends StatefulWidget {
  const AddCarDialog({super.key});

  @override
  State<AddCarDialog> createState() => _AddCarDialogState();
}

class _AddCarDialogState extends State<AddCarDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _category = TextEditingController();
  final _plate = TextEditingController();
  final _rate = TextEditingController();
  final _chassis = TextEditingController();
  final _odometer = TextEditingController();
  final _maintenance = TextEditingController();
  final _currentRenter = TextEditingController();
  final _rentalDays = TextEditingController();
  CloudinaryImageAsset? _image;
  DateTime? _renewal;
  CarRentalStatus _status = CarRentalStatus.available;
  CarDriverOption _driverOption = CarDriverOption.withoutDriver;
  bool _weddingCar = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _plate.dispose();
    _rate.dispose();
    _chassis.dispose();
    _odometer.dispose();
    _maintenance.dispose();
    _currentRenter.dispose();
    _rentalDays.dispose();
    super.dispose();
  }

  Future<void> _chooseRenewalDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _renewal ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null && mounted) setState(() => _renewal = selected);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add car'),
    content: SizedBox(
      width: 560,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CarImagePicker(
                onUploaded: (asset) => setState(() => _image = asset),
              ),
              const SizedBox(height: 18),
              _field(_name, 'Car name', required: true),
              _field(_category, 'Category / model', required: true),
              _field(_plate, 'Plate number', required: true),
              _field(_rate, 'Daily rate', required: true, number: true),
              DropdownButtonFormField<CarRentalStatus>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Rental status'),
                items: CarRentalStatus.values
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
                const SizedBox(height: 10),
                _field(_currentRenter, 'Rented by', required: true),
                _field(
                  _rentalDays,
                  'Rental duration (days)',
                  required: true,
                  number: true,
                  integer: true,
                  positive: true,
                ),
              ],
              _field(_chassis, 'Chassis number'),
              _field(_odometer, 'Odometer (km)', number: true, integer: true),
              OutlinedButton.icon(
                onPressed: _chooseRenewalDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(
                  _renewal == null
                      ? 'Registration renewal date (optional)'
                      : 'Renewal: ${_renewal!.day}/${_renewal!.month}/${_renewal!.year}',
                ),
              ),
              const SizedBox(height: 10),
              _field(_maintenance, 'Maintenance notes', maxLines: 2),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Wedding car'),
                value: _weddingCar,
                onChanged: (value) => setState(() => _weddingCar = value),
              ),
              DropdownButtonFormField<CarDriverOption>(
                initialValue: _driverOption,
                decoration: const InputDecoration(labelText: 'Driver option'),
                items: CarDriverOption.values
                    .map(
                      (option) => DropdownMenuItem(
                        value: option,
                        child: Text(_driverLabel(option)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _driverOption = value);
                },
              ),
              if (_image == null)
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    'Upload a car photo before saving.',
                    style: TextStyle(color: Color(0xFFB42318)),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(_saving ? 'Saving…' : 'Save car'),
      ),
    ],
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool number = false,
    bool integer = false,
    bool positive = false,
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (required && text.isEmpty) {
          return 'Required';
        }
        if (number && text.isNotEmpty && num.tryParse(text) == null) {
          return 'Enter a valid number';
        }
        if (integer && text.isNotEmpty && int.tryParse(text) == null) {
          return 'Enter a whole number';
        }
        if (positive && text.isNotEmpty && (int.tryParse(text) ?? 0) <= 0) {
          return 'Enter at least 1 day';
        }
        return null;
      },
    ),
  );

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_image == null) return;
    setState(() => _saving = true);
    Navigator.pop(context, {
      'name': _name.text.trim(),
      'category': _category.text.trim(),
      'plate': _plate.text.trim(),
      'dailyRate': num.parse(_rate.text.trim()),
      'status': _status,
      'currentRenter': _status == CarRentalStatus.rented
          ? _currentRenter.text.trim()
          : null,
      'rentalEndsAt': _status == CarRentalStatus.rented
          ? DateTime.now().add(
              Duration(days: int.parse(_rentalDays.text.trim())),
            )
          : null,
      'chassisNumber': _chassis.text.trim(),
      'odometerKm': _odometer.text.trim().isEmpty
          ? null
          : int.parse(_odometer.text.trim()),
      'registrationRenewal': _renewal,
      'maintenanceSummary': _maintenance.text.trim(),
      'isWeddingCar': _weddingCar,
      'driverOption': _driverOption,
      'image': _image!,
    });
  }

  String _driverLabel(CarDriverOption option) => switch (option) {
    CarDriverOption.withoutDriver => 'Without driver',
    CarDriverOption.withDriver => 'With driver',
    CarDriverOption.both => 'With or without driver',
  };

  String _statusLabel(CarRentalStatus status) => switch (status) {
    CarRentalStatus.available => 'Available',
    CarRentalStatus.rented => 'Rented',
    CarRentalStatus.maintenance => 'Maintenance',
  };
}
