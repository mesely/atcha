import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../domain/entitlement.dart';
import '../domain/store.dart';

/// Sends a store transaction to the `verify-purchase` edge function, which
/// checks it with Apple / Google, binds it to this account and answers with
/// the couple's entitlement (`my_entitlement`). The only way premium starts.
abstract interface class PurchaseVerifier {
  Future<Entitlement> verify(StorePurchase purchase);
}

class EdgeFunctionPurchaseVerifier implements PurchaseVerifier {
  EdgeFunctionPurchaseVerifier(this._client);

  final SupabaseClient _client;

  @override
  Future<Entitlement> verify(StorePurchase purchase) async {
    final receipt = purchase.receipt;
    if (receipt == null || receipt.isEmpty) {
      throw const PurchaseException(PurchaseProblem.invalidReceipt);
    }
    try {
      final response = await _client.functions.invoke(
        'verify-purchase',
        body: {
          'platform': purchase.platform,
          'product_id': purchase.productId,
          'receipt': receipt,
        },
      );
      final data = response.data;
      if (data is! Map) {
        throw const PurchaseException(PurchaseProblem.unknown);
      }
      return Entitlement.fromJson(data.cast<String, Object?>());
    } on FunctionException catch (e) {
      final details = e.details;
      final code = details is Map ? details['error'] : null;
      throw PurchaseException(PurchaseProblem.fromCode(code));
    } on PurchaseException {
      rethrow;
    } on Object {
      throw const PurchaseException(PurchaseProblem.unavailable);
    }
  }
}

final purchaseVerifierProvider = Provider<PurchaseVerifier>(
  (ref) => EdgeFunctionPurchaseVerifier(ref.watch(supabaseClientProvider)),
);
