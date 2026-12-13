import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:poke_app/src/features/pokemons/data/data.dart';
import 'package:poke_app/src/features/pokemons/domain/domain.dart';
import 'package:poke_app/src/features/pokemons/domain/repositories/pokemons_repository.dart';
import 'package:poke_app/src/features/pokemons/domain/use_cases/filter_by_type_use_case.dart';
import 'package:poke_app/src/features/pokemons/domain/use_cases/search_pokemons_use_case.dart';

class MockPokemonsRepository extends Mock implements PokemonsRepository {}

void main() {
  late MockPokemonsRepository mockRepository;
  final tList = [
    PokemonModel(id: 1, name: 'Bulbasaur'),
    PokemonModel(id: 4, name: 'Charmander'),
  ];

  setUp(() {
    mockRepository = MockPokemonsRepository();
  });

  group('SearchPokemonsUseCaseImpl', () {
    late SearchPokemonsUseCaseImpl useCase;

    setUp(() {
      useCase = SearchPokemonsUseCaseImpl(pokemonsRepository: mockRepository);
    });

    test('delega busca ao repositório', () {
      when(() => mockRepository.searchPokemon(tList, 'char'))
          .thenReturn([tList[1]]);

      final result = useCase.call(tList, 'char');

      expect(result, hasLength(1));
      expect(result.first.name, 'Charmander');
      verify(() => mockRepository.searchPokemon(tList, 'char')).called(1);
    });

    test('propaga exceção do repositório', () {
      when(() => mockRepository.searchPokemon(any(), any()))
          .thenThrow(StateError('falha'));

      expect(() => useCase.call(tList, 'x'), throwsStateError);
    });
  });

  group('FilterByTypeUseCaseImpl', () {
    late FilterByTypeUseCaseImpl useCase;

    setUp(() {
      useCase = FilterByTypeUseCaseImpl(pokemonsRepository: mockRepository);
    });

    test('delega filtro por tipo ao repositório', () {
      when(() => mockRepository.filterByType(tList, 'fire'))
          .thenReturn([tList[1]]);

      final result = useCase.call(tList, 'fire');

      expect(result, hasLength(1));
      verify(() => mockRepository.filterByType(tList, 'fire')).called(1);
    });

    test('aceita tipo nulo e delega ao repositório', () {
      when(() => mockRepository.filterByType(tList, null)).thenReturn(tList);

      final result = useCase.call(tList, null);

      expect(result, hasLength(2));
      verify(() => mockRepository.filterByType(tList, null)).called(1);
    });
  });
}