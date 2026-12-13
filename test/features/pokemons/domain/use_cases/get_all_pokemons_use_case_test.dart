import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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
  group('GetAllPokemonsUseCaseImpl', () {
    late MockPokemonsRepository mockRepository;
    late GetAllPokemonsUseCaseImpl useCase;

    setUpAll(() {
      registerFallbackValue(
        SuccessResult<List<PokemonEntity>, PokemonException>(value: []),
      );
    });

    setUp(() {
      mockRepository = MockPokemonsRepository();
      useCase = GetAllPokemonsUseCaseImpl(pokemonsRepository: mockRepository);
    });

    test('delegates call to repository', () async {
      final expected = SuccessResult<List<PokemonModel>, PokemonException>(
        value: [PokemonModel(id: 1, name: 'Bulbasaur')],
      );
      when(() => mockRepository.getAllPokemon()).thenAnswer((_) async => expected);

      final result = await useCase.call();

      expect(result, expected);
      verify(() => mockRepository.getAllPokemon()).called(1);
    });
  });
}
