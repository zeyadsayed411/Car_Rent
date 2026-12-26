import 'package:material_ui/material_ui.dart';

import '../../../shared/presentation/admin_page_shell.dart';
import '../../../shared/widgets/admin_ui_components.dart';
import '../viewmodels/cars_view_model.dart';

/// Cars feature screen. Presentation data is currently supplied by the UI preview.
class CarsPage extends StatelessWidget {
  const CarsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cars = CarsViewModel().cars;
    final mobile = MediaQuery.sizeOf(context).width < 600;
    return AdminPageShell(title: 'Cars', subtitle: 'Manage your fleet, pricing and availability.', child: Column(children: [AdminToolbar(searchHint: 'Search cars...', actionLabel: 'Add car'), const SizedBox(height: 18), if (mobile) ...cars.map((car) => AdminMobileRecord(title: car.name, details: '${car.category} · ${car.plate} · ${car.dailyRate} / day', status: car.availability)) else AdminDataTable(headers: const ['Vehicle', 'Category', 'Plate', 'Daily rate', 'Status'], rows: cars.map((car) => [car.name, car.category, car.plate, '${car.dailyRate} / day', car.availability]).toList())]));
  }
}
