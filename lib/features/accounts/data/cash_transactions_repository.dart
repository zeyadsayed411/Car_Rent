import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/entities/cash_transaction.dart';

class CashTransactionsRepository {
  CashTransactionsRepository(this._client);
  final SupabaseClient _client;

  Future<List<CashTransaction>> fetch({
    required String companyId,
    required String branchId,
    DateTime? from,
  }) async {
    var query = _client
        .from('cash_transactions')
        .select('*, cars(name, plate)')
        .eq('company_id', companyId)
        .eq('branch_id', branchId);
    if (from != null) {
      query = query.gte('occurred_at', from.toUtc().toIso8601String());
    }
    final rows = await query.order('occurred_at', ascending: false);
    return rows
        .map(
          (row) => CashTransaction(
            id: row['id'] as String,
            type: row['transaction_type'] as String,
            category: row['category'] as String,
            amount: row['amount'] as num,
            paymentMethod: row['payment_method'] as String,
            occurredAt: DateTime.parse(row['occurred_at'] as String).toLocal(),
            partyName: row['party_name'] as String?,
            note: row['note'] as String?,
            carName: (row['cars'] as Map<String, dynamic>?)?['name'] as String?,
            carPlate: (row['cars'] as Map<String, dynamic>?)?['plate'] as String?,
          ),
        )
        .toList(growable: false);
  }

  Future<Map<String, List<Map<String, dynamic>>>> fetchExportData({
    required String companyId,
    required String branchId,
  }) async {
    final transactionRows = await _client
        .from('cash_transactions')
        .select(
          'transaction_type, category, amount, party_name, payment_method, note, occurred_at, rental_record_id, maintenance_record_id, cars(name, plate)',
        )
        .eq('company_id', companyId)
        .eq('branch_id', branchId)
        .order('occurred_at', ascending: true);
    final rentalRows = await _client
        .from('rental_records')
        .select(
          'customer_name, rental_days, amount_paid, payment_method, started_at, rental_ends_at, cars(name, plate)',
        )
        .eq('company_id', companyId)
        .eq('branch_id', branchId)
        .order('started_at', ascending: true);
    final maintenanceRows = await _client
        .from('maintenance_records')
        .select(
          'cost_amount, payment_method, details, started_at, expected_completion_at, cars(name, plate)',
        )
        .eq('company_id', companyId)
        .eq('branch_id', branchId)
        .order('started_at', ascending: true);
    return {
      'transactions': transactionRows.cast<Map<String, dynamic>>(),
      'rentals': rentalRows.cast<Map<String, dynamic>>(),
      'maintenance': maintenanceRows.cast<Map<String, dynamic>>(),
    };
  }

  Future<void> create({
    required String companyId,
    required String branchId,
    required String createdBy,
    required String type,
    required String category,
    required num amount,
    required String paymentMethod,
    required DateTime occurredAt,
    String? partyName,
    String? note,
  }) async {
    await _client.from('cash_transactions').insert({
      'company_id': companyId,
      'branch_id': branchId,
      'created_by': createdBy,
      'transaction_type': type,
      'category': category,
      'amount': amount,
      'payment_method': paymentMethod,
      'occurred_at': occurredAt.toUtc().toIso8601String(),
      'party_name': _clean(partyName),
      'note': _clean(note),
    });
  }

  static String? _clean(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();
}
