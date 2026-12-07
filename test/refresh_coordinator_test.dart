import 'package:baby_care/core/network/refresh_cordinator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RefreshCoordinator', () {
    test('waiters receive the refresh result', () async {
      final lock = RefreshCoordinator();
      lock.start();

      final waiter = lock.wait();
      expect(lock.isRefreshing, isTrue);

      lock.finish(true);

      expect(await waiter, isTrue);
      expect(lock.isRefreshing, isFalse);
    });

    test('finish(false) notifies waiters of failure', () async {
      final lock = RefreshCoordinator();
      lock.start();

      final waiter = lock.wait();
      lock.finish(false);

      expect(await waiter, isFalse);
    });
  });
}
