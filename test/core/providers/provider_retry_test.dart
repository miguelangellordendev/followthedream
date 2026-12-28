import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:followthedream/core/providers/provider_retry.dart';

void main() {
  test(
    'no reintenta automáticamente un provider que lanza una excepción',
    () async {
      var intentos = 0;
      final provider = FutureProvider<int>((ref) async {
        intentos++;
        throw Exception('Error de consulta');
      });
      final container = ProviderContainer(retry: noAutomaticProviderRetry);
      addTearDown(container.dispose);

      await expectLater(
        container.read(provider.future),
        throwsA(isA<Exception>()),
      );

      expect(intentos, 1);
    },
  );
}
