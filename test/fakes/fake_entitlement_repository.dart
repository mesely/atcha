import 'package:atcha/features/premium/data/entitlement_repository.dart';
import 'package:atcha/features/premium/domain/entitlement.dart';

class FakeEntitlementRepository implements EntitlementRepository {
  FakeEntitlementRepository([this.entitlement = Entitlement.free]);

  Entitlement entitlement;
  int fetchCount = 0;

  @override
  Future<Entitlement> fetch() async {
    fetchCount++;
    return entitlement;
  }
}
