import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../../shared/presentation/admin_page_shell.dart';
import '../../data/cash_transactions_repository.dart';
import '../../domain/entities/cash_transaction.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  late final _repository = CashTransactionsRepository(Supabase.instance.client);
  late Future<List<CashTransaction>> _transactions = _load();

  Future<List<CashTransaction>> _load() {
    final user = AuthViewModel.currentUser!;
    return _repository.fetch(
      companyId: user.companyId,
      branchId: user.branchId,
    );
  }

  Future<void> _addTransaction() async {
    final user = AuthViewModel.currentUser!;
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _TransactionDialog(
        repository: _repository,
        companyId: user.companyId,
        branchId: user.branchId,
        createdBy: Supabase.instance.client.auth.currentUser!.id,
      ),
    );
    if (saved == true && mounted) setState(() => _transactions = _load());
  }

  Future<void> _exportExcelSheet() async {
    final l10n = AppLocalizations.of(context);
    final user = AuthViewModel.currentUser!;
    try {
      final export = await _repository.fetchExportData(
        companyId: user.companyId,
        branchId: user.branchId,
      );
      final lines = <List<String>>[
        [
          'Record type',
          'Customer / supplier',
          'Vehicle',
          'Plate',
          'Amount EGP',
          'Payment method',
          'Duration days',
          'Start date',
          'Expected end date',
          'Details',
        ],
      ];
      for (final row in export['rentals']!) {
        final car = row['cars'] as Map<String, dynamic>? ?? const {};
        lines.add([
          'Rental',
          '${row['customer_name'] ?? ''}',
          '${car['name'] ?? ''}',
          '${car['plate'] ?? ''}',
          '${row['amount_paid'] ?? ''}',
          '${row['payment_method'] ?? ''}',
          '${row['rental_days'] ?? ''}',
          '${row['started_at'] ?? ''}',
          '${row['rental_ends_at'] ?? ''}',
          '',
        ]);
      }
      for (final row in export['maintenance']!) {
        final car = row['cars'] as Map<String, dynamic>? ?? const {};
        final started = DateTime.tryParse('${row['started_at'] ?? ''}');
        final expected = DateTime.tryParse(
          '${row['expected_completion_at'] ?? ''}',
        );
        final days = started == null || expected == null
            ? ''
            : '${expected.difference(started).inDays}';
        lines.add([
          'Maintenance',
          '',
          '${car['name'] ?? ''}',
          '${car['plate'] ?? ''}',
          '${row['cost_amount'] ?? ''}',
          '${row['payment_method'] ?? ''}',
          days,
          '${row['started_at'] ?? ''}',
          '${row['expected_completion_at'] ?? ''}',
          '${row['details'] ?? ''}',
        ]);
      }
      for (final row in export['transactions']!) {
        if (row['rental_record_id'] != null ||
            row['maintenance_record_id'] != null) {
          continue;
        }
        final car = row['cars'] as Map<String, dynamic>? ?? const {};
        lines.add([
          '${row['transaction_type'] ?? ''}',
          '${row['party_name'] ?? ''}',
          '${car['name'] ?? ''}',
          '${car['plate'] ?? ''}',
          '${row['amount'] ?? ''}',
          '${row['payment_method'] ?? ''}',
          '',
          '${row['occurred_at'] ?? ''}',
          '',
          '${row['note'] ?? row['category'] ?? ''}',
        ]);
      }
      final csv = lines
          .map((line) => line.map(_csvCell).join(','))
          .join('\r\n');
      final uri = await FilePicker.saveFile(
        fileName: 'car_rent_branch_cash_backup.csv',
        dialogTitle: l10n.exportExcel,
        mimeType: 'text/csv',
        bytes: utf8.encode('\uFEFF$csv'),
      );
      if (!mounted || uri == null) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.reportExported)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not export report: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AdminPageShell(
      title: l10n.accountsTitle,
      subtitle: l10n.accountsSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _exportExcelSheet,
                icon: const Icon(Icons.download_outlined),
                label: Text(l10n.exportExcel),
              ),
              FilledButton.icon(
                onPressed: _addTransaction,
                icon: const Icon(Icons.add),
                label: Text(l10n.addTransaction),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<CashTransaction>>(
            future: _transactions,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              if (snapshot.hasError) {
                return _ErrorCard(message: '${snapshot.error}');
              }
              final rows = snapshot.data ?? const <CashTransaction>[];
              final incoming = rows
                  .where((row) => row.type == 'income')
                  .fold<num>(0, (sum, row) => sum + row.amount);
              final outgoing = rows
                  .where((row) => row.type == 'expense')
                  .fold<num>(0, (sum, row) => sum + row.amount);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth > 650;
                      final cards = [
                        _TotalCard(
                          title: l10n.cashIn,
                          amount: incoming,
                          color: const Color(0xFF15803D),
                        ),
                        _TotalCard(
                          title: l10n.cashOut,
                          amount: outgoing,
                          color: const Color(0xFFB91C1C),
                        ),
                        _TotalCard(
                          title: l10n.netCashFlow,
                          amount: incoming - outgoing,
                          color: const Color(0xFF0369A1),
                        ),
                      ];
                      return wide
                          ? Row(
                              children: cards
                                  .map(
                                    (card) => Expanded(
                                      child: Padding(
                                        padding:
                                            const EdgeInsetsDirectional.only(
                                              end: 12,
                                            ),
                                        child: card,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            )
                          : Column(
                              children: cards
                                  .map(
                                    (card) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      child: card,
                                    ),
                                  )
                                  .toList(),
                            );
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.allTransactions,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (rows.isEmpty)
                    _ErrorCard(
                      message:
                          '${l10n.noTransactions}. ${l10n.noTransactionsHint}',
                    )
                  else
                    ...rows.map(
                      (row) => Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Icon(
                              row.type == 'income'
                                  ? Icons.south_west
                                  : Icons.north_east,
                              color: row.type == 'income'
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFFB91C1C),
                            ),
                          ),
                          title: Text(_categoryLabel(l10n, row.category)),
                          subtitle: Text(
                            [
                              if ((row.partyName ?? '').isNotEmpty)
                                row.partyName!,
                              if ((row.carName ?? '').isNotEmpty)
                                [
                                  row.carName!,
                                  if ((row.carPlate ?? '').isNotEmpty)
                                    row.carPlate!,
                                ].join(' · '),
                              _paymentMethodLabel(l10n, row.paymentMethod),
                              if ((row.note ?? '').isNotEmpty) row.note!,
                              '${row.occurredAt.year}-${row.occurredAt.month.toString().padLeft(2, '0')}-${row.occurredAt.day.toString().padLeft(2, '0')}',
                            ].join(' · '),
                          ),
                          trailing: Text(
                            '${row.type == 'income' ? '+' : '−'} ${row.amount.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: row.type == 'income'
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFFB91C1C),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

String _csvCell(String value) => '"${value.replaceAll('"', '""')}"';

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.title,
    required this.amount,
    required this.color,
  });
  final String title;
  final num amount;
  final Color color;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF64748B))),
          const SizedBox(height: 8),
          Text(
            amount.toStringAsFixed(2),
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: const EdgeInsets.all(22), child: Text(message)),
  );
}

class _TransactionDialog extends StatefulWidget {
  const _TransactionDialog({
    required this.repository,
    required this.companyId,
    required this.branchId,
    required this.createdBy,
  });
  final CashTransactionsRepository repository;
  final String companyId, branchId, createdBy;
  @override
  State<_TransactionDialog> createState() => _TransactionDialogState();
}

class _TransactionDialogState extends State<_TransactionDialog> {
  final _amount = TextEditingController();
  final _party = TextEditingController();
  final _note = TextEditingController();
  String _type = 'income';
  String _category = 'rental_payment';
  String _method = 'cash';
  bool _busy = false;
  @override
  void dispose() {
    _amount.dispose();
    _party.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = _type == 'income'
        ? {
            'rental_payment': l10n.rentalPayment,
            'advance_payment': l10n.advancePayment,
            'deposit': l10n.deposit,
            'other_income': l10n.otherIncome,
          }
        : {
            'fuel': l10n.fuel,
            'maintenance': l10n.maintenance,
            'licensing': l10n.licensing,
            'insurance': l10n.insurance,
            'payroll': l10n.payroll,
            'gps': l10n.gps,
            'cleaning': l10n.cleaning,
            'refund': l10n.refund,
            'other_expense': l10n.otherExpense,
          };
    if (!categories.containsKey(_category)) _category = categories.keys.first;
    return AlertDialog(
      title: Text(l10n.addTransaction),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'income', label: Text(l10n.income)),
                  ButtonSegment(value: 'expense', label: Text(l10n.expense)),
                ],
                selected: {_type},
                onSelectionChanged: (value) => setState(() {
                  _type = value.first;
                  _category = _type == 'income' ? 'rental_payment' : 'fuel';
                }),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(labelText: l10n.category),
                items: categories.entries
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _category = value!),
              ),
              TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.amount),
              ),
              TextField(
                controller: _party,
                decoration: InputDecoration(labelText: l10n.partyName),
              ),
              DropdownButtonFormField<String>(
                initialValue: _method,
                decoration: InputDecoration(labelText: l10n.paymentMethod),
                items:
                    {
                          'cash': l10n.cash,
                          'instapay': l10n.instapay,
                          'bank_transfer': l10n.bankTransfer,
                          'card': l10n.card,
                          'mobile_wallet': l10n.wallet,
                        }.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                onChanged: (value) => setState(() => _method = value!),
              ),
              TextField(
                controller: _note,
                decoration: InputDecoration(labelText: l10n.description),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _busy
              ? null
              : () async {
                  final amount = num.tryParse(_amount.text.trim());
                  if (amount == null || amount <= 0) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l10n.amount)));
                    return;
                  }
                  setState(() => _busy = true);
                  try {
                    await widget.repository.create(
                      companyId: widget.companyId,
                      branchId: widget.branchId,
                      createdBy: widget.createdBy,
                      type: _type,
                      category: _category,
                      amount: amount,
                      paymentMethod: _method,
                      occurredAt: DateTime.now(),
                      partyName: _party.text,
                      note: _note.text,
                    );
                    if (context.mounted) Navigator.pop(context, true);
                  } catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text('$error')));
                    }
                  } finally {
                    if (mounted) setState(() => _busy = false);
                  }
                },
          child: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(),
                )
              : Text(l10n.saveTransaction),
        ),
      ],
    );
  }
}

String _categoryLabel(AppLocalizations l10n, String category) =>
    switch (category) {
      'rental_payment' => l10n.rentalPayment,
      'advance_payment' => l10n.advancePayment,
      'deposit' => l10n.deposit,
      'fuel' => l10n.fuel,
      'maintenance' => l10n.maintenance,
      'licensing' => l10n.licensing,
      'insurance' => l10n.insurance,
      'payroll' => l10n.payroll,
      'gps' => l10n.gps,
      'cleaning' => l10n.cleaning,
      'refund' => l10n.refund,
      'other_income' => l10n.otherIncome,
      _ => l10n.otherExpense,
    };

String _paymentMethodLabel(AppLocalizations l10n, String method) =>
    switch (method) {
      'cash' => l10n.cash,
      'instapay' => l10n.instapay,
      'mobile_wallet' => l10n.wallet,
      'bank_transfer' => l10n.bankTransfer,
      'card' => l10n.card,
      _ => method,
    };
