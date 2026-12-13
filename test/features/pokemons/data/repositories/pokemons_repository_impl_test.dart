import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:poke_app/src/common/enums/pokemons_enums.dart';
import 'package:poke_app/src/common/patterns/result_pattern.dart';
import 'package:poke_app/src/features/pokemons/data/data.dart';
import 'package:poke_app/src/features/pokemons/domain/domain.dart';

import 'package:poke_app/src/common/services/analytics_service.dart';
import 'package:poke_app/src/common/services/connection_service.dart';
import 'package:poke_app/src/common/services/http_service.dart';
import 'package:poke_app/src/features/pokemons/data/data_sources/pokemons_data_source.dart';
import 'package:poke_app/src/features/pokemons/domain/repositories/pokemons_repository.dart';
import 'package:poke_app/src/features/pokemons/domain/use_cases/filter_by_type_use_case.dart';
import 'package:poke_app/src/features/pokemons/domain/use_cases/get_all_pokemons_use_case.dart';
import 'package:poke_app/src/features/pokemons/domain/use_cases/get_related_pokemons_use_case.dart';
import 'package:poke_app/src/features/pokemons/domain/use_cases/search_pokemons_use_case.dart';
import 'package:poke_app/src/features/pokemons/domain/use_cases/sort_pokemons_use_case.dart';
import 'package:poke_app/src/features/pokemons/presentation/view_models/pokemons_view_model.dart';

class MockAnalyticsService extends Mock implements AnalyticsService {}
class MockConnectionService extends Mock implements ConnectionService {}
class MockHttpService extends Mock implements HttpService {}
class MockPokemonsDataSource extends Mock implements PokemonsDataSource {}
class MockPokemonsRepository extends Mock implements PokemonsRepository {}
class MockFilterByTypeUseCase extends Mock implements FilterByTypeUseCase {}
class MockGetAllPokemonsUseCase extends Mock implements GetAllPokemonsUseCase {}
class MockGetRelatedPokemonsUseCase extends Mock implements GetRelatedPokemonsUseCase {}
class MockSearchPokemonsUseCase extends Mock implements SearchPokemonsUseCase {}
class MockSortPokemonsUseCase extends Mock implements SortPokemonsUseCase {}
class MockPokemonsViewModel extends Mock implements PokemonsViewModel {}



void main() {
  group('PokemonsRepositoryImpl', () {
    late MockPokemonsDataSource mockDataSource;
    late PokemonsRepositoryImpl repository;

    final tPokemonList = [
      PokemonModel(id: 1, number: '001', name: 'Bulbasaur', type: [Type.grass]),
      PokemonModel(id: 2, number: '002', name: 'Ivysaur', type: [Type.grass]),
      PokemonModel(id: 3, number: '003', name: 'Venusaur', type: [Type.grass]),
    ];

    setUpAll(() {
      registerFallbackValue(
        SuccessResult<List<PokemonModel>, PokemonException>(value: []),
      );
    });

    setUp(() {
      mockDataSource = MockPokemonsDataSource();
      repository = PokemonsRepositoryImpl(dataSource: mockDataSource);
    });

    group('getAllPokemon', () {
      test('returns SuccessResult when data source succeeds', () async {
        final expected = SuccessResult<List<PokemonModel>, PokemonException>(
          value: tPokemonList,
        );
        when(() => mockDataSource.getAllPokemon()).thenAnswer((_) async => expected);

        final result = await repository.getAllPokemon();

        expect(result, isA<SuccessResult<List<PokemonEntity>, PokemonException>>());
        verify(() => mockDataSource.getAllPokemon()).called(1);
      });

      test('returns ErrorResult when data source fails', () async {
        final expected = ErrorResult<List<PokemonModel>, PokemonException>(
          error: PokemonException('Device not connected.'),
        );
        when(() => mockDataSource.getAllPokemon()).thenAnswer((_) async => expected);

        final result = await repository.getAllPokemon();

        expect(result, isA<ErrorResult<List<PokemonEntity>, PokemonException>>());
      });
    });

    group('searchPokemon', () {
      test('returns full list when query is empty', () {
        final result = repository.searchPokemon(tPokemonList, '');

        expect(result, tPokemonList);
      });

      test('filters by name', () {
        final result = repository.searchPokemon(tPokemonList, 'bulba');

        expect(result.length, 1);
        expect(result.first.name, 'Bulbasaur');
      });
    });

    group('sortPokemon', () {
      test('sorts alphabetically', () {
        final shuffled = [tPokemonList[2], tPokemonList[0], tPokemonList[1]];

        final result = repository.sortPokemon(shuffled, SortType.alphabetical);

        expect(result.map((p) => p.name).toList(),
            ['Bulbasaur', 'Ivysaur', 'Venusaur']);
      });

      test('sorts by number', () {
        final shuffled = [tPokemonList[2], tPokemonList[0], tPokemonList[1]];

        final result = repository.sortPokemon(shuffled, SortType.byNumber);

        expect(result.map((p) => p.id).toList(), [1, 2, 3]);
      });
    });

    group('filterByType', () {
      test('returns all when type is null or empty', () {
        expect(repository.filterByType(tPokemonList, null), tPokemonList);
        expect(repository.filterByType(tPokemonList, ''), tPokemonList);
      });

      test('filters by type name', () {
        final mixed = [
          ...tPokemonList,
          PokemonModel(id: 4, number: '004', name: 'Charmander', type: [Type.fire]),
        ];

        final result = repository.filterByType(mixed, 'fire');

        expect(result.length, 1);
        expect(result.first.name, 'Charmander');
      });
    });

    group('getRelatedPokemon', () {
      test('returns prev and next evolution matches', () {
        final ivysaur = PokemonModel(
          id: 2,
          number: '002',
          name: 'Ivysaur',
          prevEvolution: [EvolutionModel(number: '001', name: 'Bulbasaur')],
          nextEvolution: [EvolutionModel(number: '003', name: 'Venusaur')],
        );

        final result = repository.getRelatedPokemon(ivysaur, tPokemonList);

        expect(result.length, 2);
        expect(result.map((p) => p.name).toList(),
            containsAll(['Bulbasaur', 'Venusaur']));
      });
    });
  });
}
