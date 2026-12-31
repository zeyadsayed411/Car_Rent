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
        .select()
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
          ),
        )
        .toList(growable: false);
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
