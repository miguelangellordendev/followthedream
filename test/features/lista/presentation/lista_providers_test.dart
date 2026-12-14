import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:followthedream/core/database/app_database.dart'
    hide Producto, DespensaItem;
import 'package:followthedream/core/database/database_provider.dart';
import 'package:followthedream/features/lista/presentation/providers/lista_providers.dart';

void main() {
  late AppDatabase database;
  late ProviderContainer container;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  test('persiste pendientes y evita duplicados por nombre', () async {
    await container.read(listaPendienteProvider.future);
    final notifier = container.read(listaPendienteProvider.notifier);

    await notifier.anadir('Leche');
    await notifier.anadir('  LECHE  ');

    final pendientes = await database.customSelect(
      'SELECT id, nombre FROM lista_pendientes',
    ).get();

    expect(pendientes, hasLength(1));
    expect(pendientes.single.read<String>('nombre'), 'Leche');
  });

  test('marcar como comprado mueve el pendiente a la despensa', () async {
    await container.read(listaPendienteProvider.future);
    final notifier = container.read(listaPendienteProvider.notifier);

    await notifier.anadir('Pan');
    final pendiente = container.read(listaPendienteProvider).requireValue.single;

    await notifier.marcarComprado(pendiente.id);

    final pendientes = await database.customSelect(
      'SELECT id FROM lista_pendientes',
    ).get();
    final despensa = await database.select(database.despensaItems).get();

    expect(pendientes, isEmpty);
    expect(despensa, hasLength(1));
    expect(despensa.single.createdAt, isNotNull);
  });
}
