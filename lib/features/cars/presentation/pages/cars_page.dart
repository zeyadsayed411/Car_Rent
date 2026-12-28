import 'package:material_ui/material_ui.dart';

import '../../../shared/presentation/admin_page_shell.dart';
import '../../../shared/widgets/admin_ui_components.dart';
import '../viewmodels/cars_view_model.dart';

class CarsPage extends StatelessWidget {
  const CarsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cars = CarsViewModel().cars;
    return AdminPageShell(
      title: 'Cars',
      subtitle: 'Manage your fleet, pricing and availability.',
      child: cars.isEmpty
          ? const AdminEmptyState(
              icon: Icons.directions_car_outlined,
              title: 'No vehicles yet',
              message: 'Vehicles will appear here after they are added to the fleet.',
            )
          : AdminDataTable(
              headers: const [
                'Vehicle',
                'Category',
                'Plate',
                'Daily rate',
                'Status',
              ],
              rows: cars
                  .map(
                    (car) => [
                      car.name,
                      car.category,
                      car.plate,
                      '${car.dailyRate} / day',
                      car.availability,
                    ],
                  )
                  .toList(),
            ),
    );
  }
}
