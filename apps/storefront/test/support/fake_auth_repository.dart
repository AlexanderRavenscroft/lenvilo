import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:storefront/features/auth/domain/auth_repository.dart';
import 'package:storefront/features/auth/domain/auth_user.dart';

const shopper = AuthUser(id: 'shopper-1', email: 'alex@example.com');
const otherShopper = AuthUser(id: 'shopper-2', email: 'sam@example.com');

class FakeAuthRepository extends Fake implements AuthRepository {
  final _users = StreamController<AuthUser?>.broadcast();

  void emitUser(AuthUser? user) => _users.add(user);

  @override
  Stream<AuthUser?> watchUser() => _users.stream;

  Future<void> close() => _users.close();
}
