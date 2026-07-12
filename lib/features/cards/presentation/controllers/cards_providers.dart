import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_cards/features/cards/data/data_sources/cards_local_datasource.dart';
import 'package:my_cards/features/cards/data/data_sources/cards_mock_datasource.dart';
import 'package:my_cards/features/cards/data/repositories/cards_repository_impl.dart';
import 'package:my_cards/features/cards/domain/repositories/cards_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cards_providers.g.dart';

@Riverpod(keepAlive: true)
FlutterSecureStorage secureStorage(Ref ref) {
  return const FlutterSecureStorage();
}

@Riverpod(keepAlive: true)
CardsLocalDataSource cardsLocalDataSource(Ref ref) {
  return CardsLocalDataSource(storage: ref.watch(secureStorageProvider));
}

@Riverpod(keepAlive: true)
CardsMockDataSource cardsMockDataSource(Ref ref) {
  return CardsMockDataSource();
}

@Riverpod(keepAlive: true)
CardsRepository cardsRepository(Ref ref) {
  return CardsRepositoryImpl(
    localDataSource: ref.watch(cardsLocalDataSourceProvider),
    mockDataSource: ref.watch(cardsMockDataSourceProvider),
  );
}
