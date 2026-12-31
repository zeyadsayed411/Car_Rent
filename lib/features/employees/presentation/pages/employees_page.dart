import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/fleet_theme.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../../shared/presentation/admin_page_shell.dart';
import '../../../shared/widgets/admin_ui_components.dart';
import '../../data/employee_admin_repository.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  late final EmployeeAdminRepository _repository = EmployeeAdminRepository(
    Supabase.instance.client,
    companyId: AuthViewModel.currentUser!.companyId,
  );
  late Future<List<EmployeeSummary>> _employees = _repository.getEmployees();

  void _reload() => setState(() => _employees = _repository.getEmployees());

  Future<void> _addEmployee() async {
    final result = await showDialog<CreatedEmployee>(
      context: context,
      builder: (context) => _AddEmployeeDialog(repository: _repository),
    );
    if (result == null || !mounted) return;
    _reload();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Employee account created'),
        content: SelectableText(
          'Username: ${result.username}\nTemporary password: ${result.temporaryPassword}\n\nShare these credentials with the employee. The password is shown once, and they must change it after signing in.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _resetEmployeePassword(EmployeeSummary employee) async {
    final temporaryPassword = await showDialog<String>(
      context: context,
      builder: (context) => _ResetEmployeePasswordDialog(employee: employee),
    );
    if (temporaryPassword == null || !mounted) return;
    try {
      await _repository.resetEmployeePassword(
        userId: employee.userId,
        temporaryPassword: temporaryPassword,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Temporary password set'),
          content: SelectableText(
            'Username: ${employee.username}\nTemporary password: $temporaryPassword\n\nShare it with the employee. They must choose a new password of at least 8 characters after signing in.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not reset password: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AdminPageShell(
    title: 'Employees',
    subtitle: 'Manage staff access and review sign-in activity.',
    child: FutureBuilder<List<EmployeeSummary>>(
      future: _employees,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          );
        }
        if (snapshot.hasError) {
          return AdminEmptyState(
            icon: Icons.error_outline,
            title: 'Could not load employees',
            message:
                'Check that the company and staff migrations are applied, then try again. ${snapshot.error}',
          );
        }
        final employees = snapshot.data ?? const [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _addEmployee,
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Add employee'),
              ),
            ),
            const SizedBox(height: 16),
            if (employees.isEmpty)
              const AdminEmptyState(
                icon: Icons.groups_outlined,
                title: 'No employees yet',
                message: 'Add an employee to this company and branch to create their username and temporary password.',
              )
            else
              ...employees.map(
                (employee) => _EmployeeCard(
                  employee: employee,
                  onResetPassword: () => _resetEmployeePassword(employee),
                  onViewActivity: () => showDialog<void>(
                    context: context,
                    builder: (_) => _EmployeeActivityDialog(
                      repository: _repository,
                      employee: employee,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _AddEmployeeDialog extends StatefulWidget {
  const _AddEmployeeDialog({required this.repository});

  final EmployeeAdminRepository repository;

  @override
  State<_AddEmployeeDialog> createState() => _AddEmployeeDialogState();
}

class _AddEmployeeDialogState extends State<_AddEmployeeDialog> {
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _branchCode = TextEditingController();
  final _temporaryPassword = TextEditingController();
  bool _showTemporaryPassword = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _branchCode.dispose();
    _temporaryPassword.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_name.text.trim().isEmpty ||
        _username.text.trim().isEmpty ||
        _branchCode.text.trim().isEmpty ||
        _temporaryPassword.text.length < 8) {
      setState(
        () => _error = _temporaryPassword.text.length < 8
            ? 'Set a temporary password with at least 8 characters.'
            : 'Complete the employee name, username, and branch code.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final employee = await widget.repository.createEmployee(
        name: _name.text,
        username: _username.text,
        branchCode: _branchCode.text,
        temporaryPassword: _temporaryPassword.text,
      );
      if (mounted) Navigator.pop(context, employee);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Add employee'),
    content: SizedBox(
      width: 420,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Set a temporary password for the employee. They must change it on first sign-in.',
              style: TextStyle(color: FleetColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Employee name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _username,
              decoration: const InputDecoration(
                labelText: 'Unique username',
                helperText: 'Unique across all companies and branches.',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _branchCode,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Branch code',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _temporaryPassword,
              obscureText: !_showTemporaryPassword,
              decoration: InputDecoration(
                labelText: 'Temporary password',
                helperText: 'At least 8 characters.',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: _showTemporaryPassword
                      ? 'Hide password'
                      : 'Show password',
                  onPressed: () => setState(
                    () => _showTemporaryPassword = !_showTemporaryPassword,
                  ),
                  icon: Icon(
                    _showTemporaryPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: Color(0xFFB42318))),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _busy ? null : _create,
        child: _busy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Create account'),
      ),
    ],
  );
}

class _EmployeeCard extends StatelessWidget {
  const _EmployeeCard({
    required this.employee,
    required this.onResetPassword,
    required this.onViewActivity,
  });

  final EmployeeSummary employee;
  final VoidCallback onResetPassword;
  final VoidCallback onViewActivity;

  @override
  Widget build(BuildContext context) {
    final lastLogin = employee.lastLoginAt;
    final lastLogout = employee.lastLogoutAt;
    final lastSeen = employee.lastSeenAt;
    final isActive =
        lastLogout == null &&
        lastSeen != null &&
        DateTime.now().difference(lastSeen) < const Duration(minutes: 3);
    final presenceLabel = isActive
        ? 'Active now'
        : lastLogin == null
        ? 'No sign-in yet'
        : lastLogout != null
        ? 'Logged out'
        : 'No logout recorded';
    final presenceColor = isActive
        ? const Color(0xFF067647)
        : FleetColors.muted;

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: FleetColors.line),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE0F2FE),
                  child: Text(
                    employee.name.isEmpty
                        ? '?'
                        : employee.name[0].toUpperCase(),
                    style: const TextStyle(color: FleetColors.blue),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '@${employee.username}',
                        style: const TextStyle(
                          color: FleetColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  presenceLabel,
                  style: TextStyle(
                    color: presenceColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Wrap(
              spacing: 26,
              runSpacing: 12,
              children: [
                _ActivityField(
                  label: 'Branch',
                  value: '${employee.branchName} (${employee.branchCode})',
                ),
                _ActivityField(
                  label: 'Last login',
                  value: _formatTime(lastLogin),
                ),
                _ActivityField(
                  label: 'Last logout',
                  value: lastLogout == null
                      ? (lastLogin == null ? '—' : 'Not recorded')
                      : _formatTime(lastLogout),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onResetPassword,
                  icon: const Icon(Icons.lock_reset_outlined),
                  label: const Text('Reset password'),
                ),
                OutlinedButton.icon(
                  onPressed: onViewActivity,
                  icon: const Icon(Icons.history),
                  label: const Text('View activity'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ResetEmployeePasswordDialog extends StatefulWidget {
  const _ResetEmployeePasswordDialog({required this.employee});

  final EmployeeSummary employee;

  @override
  State<_ResetEmployeePasswordDialog> createState() =>
      _ResetEmployeePasswordDialogState();
}

class _ResetEmployeePasswordDialogState
    extends State<_ResetEmployeePasswordDialog> {
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _submit() {
    if (_password.text.length < 8) {
      setState(() => _error = 'Use at least 8 characters.');
      return;
    }
    if (_password.text != _confirmPassword.text) {
      setState(() => _error = 'The passwords do not match.');
      return;
    }
    Navigator.pop(context, _password.text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Reset ${widget.employee.name}’s password'),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Set a temporary password. The employee must change it at the next sign-in.',
            style: TextStyle(color: FleetColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            obscureText: !_showPassword,
            decoration: InputDecoration(
              labelText: 'Temporary password',
              helperText: 'At least 8 characters.',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _showPassword ? 'Hide password' : 'Show password',
                onPressed: () => setState(() => _showPassword = !_showPassword),
                icon: Icon(
                  _showPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirmPassword,
            obscureText: !_showPassword,
            decoration: const InputDecoration(
              labelText: 'Confirm temporary password',
              border: OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: Color(0xFFB42318))),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _submit,
        child: const Text('Set temporary password'),
      ),
    ],
  );
}

class _EmployeeActivityDialog extends StatelessWidget {
  const _EmployeeActivityDialog({
    required this.repository,
    required this.employee,
  });

  final EmployeeAdminRepository repository;
  final EmployeeSummary employee;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('${employee.name} activity'),
    content: SizedBox(
      width: 720,
      height: 540,
      child: FutureBuilder<EmployeeActivity>(
        future: repository.getActivity(employee.userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Could not load activity. Check that the bookings migration is applied. ${snapshot.error}',
              ),
            );
          }
          final activity = snapshot.data!;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '@${employee.username} · ${employee.branchName} (${employee.branchCode})',
                  style: const TextStyle(
                    color: FleetColors.muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Login sessions',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                if (activity.sessions.isEmpty)
                  const Text('No sign-in sessions recorded yet.')
                else
                  ...activity.sessions.map(
                    (session) => _SessionRow(session: session),
                  ),
                const Divider(height: 28),
                const Text(
                  'Bookings created',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                if (activity.rentals.isEmpty)
                  const Text('This employee has not created a booking yet.')
                else
                  ...activity.rentals.map(
                    (rental) => _RentalRow(rental: rental),
                  ),
              ],
            ),
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  );
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});

  final EmployeeSessionEntry session;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 8),
    color: const Color(0xFFF7F9FB),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 18,
        runSpacing: 10,
        children: [
          _ActivityField(
            label: 'Logged in',
            value: _formatTime(session.loginAt),
          ),
          _ActivityField(
            label: 'Last activity',
            value: _formatTime(session.lastSeenAt),
          ),
          _ActivityField(
            label: 'Logged out',
            value: session.logoutAt == null
                ? 'Not recorded (app closed or session still open)'
                : _formatTime(session.logoutAt),
          ),
        ],
      ),
    ),
  );
}

class _RentalRow extends StatelessWidget {
  const _RentalRow({required this.rental});

  final EmployeeRentalEntry rental;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 8),
    color: const Color(0xFFF7F9FB),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${rental.carName} · ${rental.carCategory} · ${rental.carPlate}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Customer: ${rental.customerName} · Pickup: ${_formatTime(rental.pickupAt)} · ${rental.rentalDays} days',
            style: const TextStyle(color: FleetColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 3),
          Text(
            '${rental.isWeddingBooking ? 'Wedding' : 'Regular'} · ${rental.rentalType == 'withDriver' ? 'With driver' : 'Without driver'} · ${rental.status}',
            style: const TextStyle(color: FleetColors.muted, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

class _ActivityField extends StatelessWidget {
  const _ActivityField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 190,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: FleetColors.muted, fontSize: 11),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            color: FleetColors.ink,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

String _formatTime(DateTime? value) {
  if (value == null) return '—';
  final date =
      '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
  final time =
      '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
  return '$date $time';
}
