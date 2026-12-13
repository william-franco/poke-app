import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:poke_app/src/common/enums/pokemons_enums.dart';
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
  setUpAll(() {
    registerFallbackValue(PokemonModel(id: 0));
    registerFallbackValue(SortType.byNumber);
  });

  final tPokemonList = [
    PokemonModel(id: 1, number: '001', name: 'Bulbasaur', type: [Type.grass]),
    PokemonModel(id: 2, number: '002', name: 'Ivysaur', type: [Type.grass]),
  ];

  group('SearchPokemonsUseCaseImpl', () {
    late MockPokemonsRepository mockRepository;
    late SearchPokemonsUseCaseImpl useCase;

    setUp(() {
      mockRepository = MockPokemonsRepository();
      useCase = SearchPokemonsUseCaseImpl(pokemonsRepository: mockRepository);
    });

    test('delegates to repository', () {
      when(() => mockRepository.searchPokemon(any(), any())).thenReturn([tPokemonList.first]);

      final result = useCase.call(tPokemonList, 'bulba');

      expect(result.length, 1);
      verify(() => mockRepository.searchPokemon(tPokemonList, 'bulba')).called(1);
    });
  });

  group('SortPokemonsUseCaseImpl', () {
    late MockPokemonsRepository mockRepository;
    late SortPokemonsUseCaseImpl useCase;

    setUp(() {
      mockRepository = MockPokemonsRepository();
      useCase = SortPokemonsUseCaseImpl(pokemonsRepository: mockRepository);
    });

    test('delegates to repository', () {
      when(() => mockRepository.sortPokemon(any(), any())).thenReturn(tPokemonList);

      final result = useCase.call(tPokemonList, SortType.byNumber);

      expect(result, tPokemonList);
      verify(() => mockRepository.sortPokemon(tPokemonList, SortType.byNumber)).called(1);
    });
  });

  group('FilterByTypeUseCaseImpl', () {
    late MockPokemonsRepository mockRepository;
    late FilterByTypeUseCaseImpl useCase;

    setUp(() {
      mockRepository = MockPokemonsRepository();
      useCase = FilterByTypeUseCaseImpl(pokemonsRepository: mockRepository);
    });

    test('delegates to repository', () {
      when(() => mockRepository.filterByType(any(), any())).thenReturn([tPokemonList.first]);

      final result = useCase.call(tPokemonList, 'grass');

      expect(result.length, 1);
      verify(() => mockRepository.filterByType(tPokemonList, 'grass')).called(1);
    });
  });

  group('GetRelatedPokemonsUseCaseImpl', () {
    late MockPokemonsRepository mockRepository;
    late GetRelatedPokemonsUseCaseImpl useCase;

    setUp(() {
      mockRepository = MockPokemonsRepository();
      useCase = GetRelatedPokemonsUseCaseImpl(pokemonsRepository: mockRepository);
    });

    test('delegates to repository', () {
      when(() => mockRepository.getRelatedPokemon(any(), any())).thenReturn([tPokemonList.first]);

      final result = useCase.call(tPokemonList[1], tPokemonList);

      expect(result.length, 1);
      verify(() => mockRepository.getRelatedPokemon(tPokemonList[1], tPokemonList))
          .called(1);
    });
  });
}
