import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:poke_app/src/common/enums/pokemons_enums.dart';
import 'package:poke_app/src/common/patterns/state_pattern.dart';
import 'package:poke_app/src/common/patterns/result_pattern.dart';
import 'package:poke_app/src/common/services/analytics_service.dart';
import 'package:poke_app/src/features/pokemons/data/data.dart';
import 'package:poke_app/src/features/pokemons/domain/entities/pokemon_entity.dart';
import 'package:poke_app/src/features/pokemons/presentation/view_models/pokemons_view_model.dart';

import 'package:poke_app/src/common/services/connection_service.dart';
import 'package:poke_app/src/common/services/http_service.dart';
import 'package:poke_app/src/features/pokemons/domain/repositories/pokemons_repository.dart';
import 'package:poke_app/src/features/pokemons/domain/use_cases/filter_by_type_use_case.dart';
import 'package:poke_app/src/features/pokemons/domain/use_cases/get_all_pokemons_use_case.dart';
import 'package:poke_app/src/features/pokemons/domain/use_cases/get_related_pokemons_use_case.dart';
import 'package:poke_app/src/features/pokemons/domain/use_cases/search_pokemons_use_case.dart';
import 'package:poke_app/src/features/pokemons/domain/use_cases/sort_pokemons_use_case.dart';

class MockAnalyticsService extends Mock implements AnalyticsService {}

class MockConnectionService extends Mock implements ConnectionService {}

class MockHttpService extends Mock implements HttpService {}

class MockPokemonsDataSource extends Mock implements PokemonsDataSource {}

class MockPokemonsRepository extends Mock implements PokemonsRepository {}

class MockFilterByTypeUseCase extends Mock implements FilterByTypeUseCase {}

class MockGetAllPokemonsUseCase extends Mock implements GetAllPokemonsUseCase {}

class MockGetRelatedPokemonsUseCase extends Mock
    implements GetRelatedPokemonsUseCase {}

class MockSearchPokemonsUseCase extends Mock implements SearchPokemonsUseCase {}

class MockSortPokemonsUseCase extends Mock implements SortPokemonsUseCase {}

class MockPokemonsViewModel extends Mock implements PokemonsViewModel {}

/// Extrai a lista de pokémon do estado de sucesso; retorna vazio caso contrário.
List<PokemonEntity> _displayedPokemon(PokemonsViewModelImpl vm) =>
    switch (vm.state) {
      SuccessState(data: final list) => list,
      _ => const [],
    };

void main() {
  setUpAll(() {
    registerFallbackValue(
      SuccessResult<List<PokemonEntity>, PokemonException>(value: []),
    );
    registerFallbackValue((
      success: true,
      message: 'Test success',
      error: null,
    ));
    registerFallbackValue(0);
    registerFallbackValue('');
    registerFallbackValue(PokemonModel(id: 0));
    registerFallbackValue(SortType.byNumber);
  });

  late MockAnalyticsService mockAnalyticsService;
  late PokemonsViewModelImpl viewModel;
  late MockGetAllPokemonsUseCase mockGetAllPokemonsUseCase;
  late MockSearchPokemonsUseCase mockSearchPokemonsUseCase;
  late MockSortPokemonsUseCase mockSortPokemonsUseCase;
  late MockFilterByTypeUseCase mockFilterByTypeUseCase;
  late MockGetRelatedPokemonsUseCase mockGetRelatedPokemonsUseCase;

  // Mock data
  final mockPokemon1 = PokemonModel(
    id: 1,
    number: '001',
    name: 'Bulbasaur',
    img: 'http://example.com/bulbasaur.png',
    type: [Type.grass, Type.poison],
    height: '0.71 m',
    weight: '6.9 kg',
    candy: 'Bulbasaur Candy',
    candyCount: 25,
    egg: Egg.the2Km,
    spawnChance: 0.69,
    avgSpawns: 69,
    spawnTime: '20:00',
    multipliers: [1.58],
    weaknesses: [Type.fire, Type.ice, Type.flying, Type.psychic],
  );

  final mockPokemon2 = PokemonModel(
    id: 4,
    number: '004',
    name: 'Charmander',
    img: 'http://example.com/charmander.png',
    type: [Type.fire],
    height: '0.61 m',
    weight: '8.5 kg',
    candy: 'Charmander Candy',
    candyCount: 25,
    egg: Egg.the2Km,
    spawnChance: 0.253,
    avgSpawns: 25.3,
    spawnTime: '08:45',
    multipliers: [1.65],
    weaknesses: [Type.water, Type.ground, Type.rock],
  );

  final mockPokemon3 = PokemonModel(
    id: 7,
    number: '007',
    name: 'Squirtle',
    img: 'http://example.com/squirtle.png',
    type: [Type.water],
    height: '0.51 m',
    weight: '9.0 kg',
    candy: 'Squirtle Candy',
    candyCount: 25,
    egg: Egg.the2Km,
    spawnChance: 0.58,
    avgSpawns: 58,
    spawnTime: '04:25',
    multipliers: [2.1],
    weaknesses: [Type.electric, Type.grass],
  );

  final mockPokemonList = [mockPokemon1, mockPokemon2, mockPokemon3];

  setUp(() {
    mockAnalyticsService = MockAnalyticsService();
    mockGetAllPokemonsUseCase = MockGetAllPokemonsUseCase();
    mockSearchPokemonsUseCase = MockSearchPokemonsUseCase();
    mockSortPokemonsUseCase = MockSortPokemonsUseCase();
    mockFilterByTypeUseCase = MockFilterByTypeUseCase();
    mockGetRelatedPokemonsUseCase = MockGetRelatedPokemonsUseCase();

    reset(mockAnalyticsService);
    reset(mockGetAllPokemonsUseCase);
    reset(mockSearchPokemonsUseCase);
    reset(mockSortPokemonsUseCase);
    reset(mockFilterByTypeUseCase);
    reset(mockGetRelatedPokemonsUseCase);

    when(
      () => mockAnalyticsService.logScreenView(
        screenName: any(named: 'screenName'),
        screenClass: any(named: 'screenClass'),
      ),
    ).thenAnswer(
      (_) async => (success: true, message: 'Screen view logged', error: null),
    );

    when(() => mockAnalyticsService.logPokemonListLoaded(any())).thenAnswer(
      (_) async => (success: true, message: 'List loaded logged', error: null),
    );

    when(() => mockAnalyticsService.logPokemonLoadError(any())).thenAnswer(
      (_) async => (success: true, message: 'Error logged', error: null),
    );

    when(
      () => mockAnalyticsService.logSearch(
        searchTerm: any(named: 'searchTerm'),
        resultsCount: any(named: 'resultsCount'),
      ),
    ).thenAnswer(
      (_) async => (success: true, message: 'Search logged', error: null),
    );

    when(
      () => mockAnalyticsService.logFilter(
        filterType: any(named: 'filterType'),
        filterValue: any(named: 'filterValue'),
      ),
    ).thenAnswer(
      (_) async => (success: true, message: 'Filter logged', error: null),
    );

    when(() => mockAnalyticsService.logSort(sortType: any(named: 'sortType')))
        .thenAnswer(
          (_) async => (success: true, message: 'Sort logged', error: null),
        );

    when(() => mockAnalyticsService.logFilterCleared()).thenAnswer(
      (_) async =>
          (success: true, message: 'Filters cleared logged', error: null),
    );

    when(() => mockAnalyticsService.logPokemonViewFromEntity(any())).thenAnswer(
      (_) async => (success: true, message: 'Pokemon view logged', error: null),
    );

    when(
      () => mockAnalyticsService.logEvolutionViewed(
        fromPokemon: any(named: 'fromPokemon'),
        toPokemon: any(named: 'toPokemon'),
      ),
    ).thenAnswer(
      (_) async => (success: true, message: 'Evolution logged', error: null),
    );

    viewModel = PokemonsViewModelImpl(
      analyticsService: mockAnalyticsService,
      getAllPokemonsUseCase: mockGetAllPokemonsUseCase,
      searchPokemonsUseCase: mockSearchPokemonsUseCase,
      sortPokemonsUseCase: mockSortPokemonsUseCase,
      filterByTypeUseCase: mockFilterByTypeUseCase,
      getRelatedPokemonsUseCase: mockGetRelatedPokemonsUseCase,
    );
  });

  tearDown(() {
    viewModel.dispose();
  });

  group('PokemonsViewModelImpl - Initial State', () {
    test('deve ter estado inicial correto', () {
      expect(viewModel.state, isA<InitialState>());
      expect(_displayedPokemon(viewModel), isEmpty);
      expect(viewModel.currentSort, SortType.byNumber);
      expect(viewModel.selectedTypeFilter, isNull);
      expect(viewModel.availableTypes, isEmpty);
    });
  });

  group('PokemonsViewModelImpl - loadPokemon com Analytics', () {
    test('deve emitir LoadingState e depois SuccessState quando carregar pokemons com sucesso E logar analytics', () async {
      when(() => mockGetAllPokemonsUseCase.call())
          .thenAnswer((_) async => SuccessResult(value: mockPokemonList));
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);

      final states = <PokemonState>[];
      viewModel.addListener(() {
        states.add(viewModel.state);
      });

      await viewModel.loadPokemon();

      expect(states.length, 2);
      expect(states[0], isA<LoadingState>());
      expect(
        states[1],
        isA<SuccessState<List<PokemonEntity>, PokemonException>>(),
      );

      final successState =
          states[1] as SuccessState<List<PokemonEntity>, PokemonException>;
      expect(successState.data, mockPokemonList);
      expect(_displayedPokemon(viewModel), mockPokemonList);

      verify(() => mockGetAllPokemonsUseCase.call()).called(1);
      verify(() => mockFilterByTypeUseCase.call(mockPokemonList, null))
          .called(1);
      verify(() => mockSearchPokemonsUseCase.call(mockPokemonList, ''))
          .called(1);
      verify(
        () => mockSortPokemonsUseCase.call(mockPokemonList, SortType.byNumber),
      ).called(1);

      verify(
        () => mockAnalyticsService.logScreenView(screenName: 'Pokedex Home'),
      ).called(1);

      verify(() => mockAnalyticsService.logPokemonListLoaded(3)).called(1);
    });

    test('deve emitir LoadingState e depois ErrorState quando ocorrer erro ao carregar pokemons E logar erro', () async {
      final exception = PokemonException('Erro ao carregar pokemons');
      when(() => mockGetAllPokemonsUseCase.call())
          .thenAnswer((_) async => ErrorResult(error: exception));

      final states = <PokemonState>[];
      viewModel.addListener(() {
        states.add(viewModel.state);
      });

      await viewModel.loadPokemon();

      expect(states.length, 2);
      expect(states[0], isA<LoadingState>());
      expect(
        states[1],
        isA<ErrorState<List<PokemonEntity>, PokemonException>>(),
      );

      final errorState =
          states[1] as ErrorState<List<PokemonEntity>, PokemonException>;
      expect(errorState.error.message, contains('Erro ao carregar pokemons'));
      expect(_displayedPokemon(viewModel), isEmpty);

      verify(() => mockGetAllPokemonsUseCase.call()).called(1);
      verifyNever(() => mockFilterByTypeUseCase.call(any(), any()));
      verifyNever(() => mockSearchPokemonsUseCase.call(any(), any()));
      verifyNever(() => mockSortPokemonsUseCase.call(any(), any()));

      verify(
        () => mockAnalyticsService.logScreenView(screenName: 'Pokedex Home'),
      ).called(1);

      verify(
        () => mockAnalyticsService.logPokemonLoadError(
          'Erro ao carregar pokemons',
        ),
      ).called(1);
    });

    test('deve notificar listeners quando o estado mudar', () async {
      when(() => mockGetAllPokemonsUseCase.call())
          .thenAnswer((_) async => SuccessResult(value: mockPokemonList));
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);

      int notifyCount = 0;
      viewModel.addListener(() {
        notifyCount++;
      });

      await viewModel.loadPokemon();

      expect(notifyCount, 2);
    });
  });

  group('PokemonsViewModelImpl - searchPokemon com Analytics', () {
    setUp(() async {
      when(() => mockGetAllPokemonsUseCase.call())
          .thenAnswer((_) async => SuccessResult(value: mockPokemonList));
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      await viewModel.loadPokemon();
    });

    test('deve filtrar pokemons pela query de busca E logar analytics', () {
      final filteredList = [mockPokemon1];
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(filteredList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(filteredList);

      clearInteractions(mockAnalyticsService);

      viewModel.searchPokemon('Bulba');

      expect(_displayedPokemon(viewModel), filteredList);
      expect(viewModel.state, isA<SuccessState>());

      verify(() => mockSearchPokemonsUseCase.call(mockPokemonList, 'Bulba'))
          .called(greaterThanOrEqualTo(1));

      verify(
        () => mockAnalyticsService.logSearch(
          searchTerm: 'Bulba',
          resultsCount: 1,
        ),
      ).called(1);
    });

    test('deve retornar todos os pokemons quando a query estiver vazia E NÃO logar analytics', () {
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);

      clearInteractions(mockAnalyticsService);

      viewModel.searchPokemon('');

      expect(_displayedPokemon(viewModel), mockPokemonList);
      verify(() => mockSearchPokemonsUseCase.call(mockPokemonList, ''))
          .called(greaterThanOrEqualTo(1));

      verifyNever(
        () => mockAnalyticsService.logSearch(
          searchTerm: '',
          resultsCount: any(named: 'resultsCount'),
        ),
      );
    });

    test('deve notificar listeners após busca', () {
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn([mockPokemon1]);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn([mockPokemon1]);

      int notifyCount = 0;
      viewModel.addListener(() {
        notifyCount++;
      });

      viewModel.searchPokemon('Bulba');

      expect(notifyCount, 1);
    });
  });

  group('PokemonsViewModelImpl - sortPokemon com Analytics', () {
    setUp(() async {
      when(() => mockGetAllPokemonsUseCase.call())
          .thenAnswer((_) async => SuccessResult(value: mockPokemonList));
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      await viewModel.loadPokemon();
    });

    test('deve ordenar pokemons por nome E logar analytics', () {
      final sortedList = [mockPokemon1, mockPokemon2, mockPokemon3];
      when(() => mockSortPokemonsUseCase.call(any(), SortType.alphabetical))
          .thenReturn(sortedList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(sortedList);
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(sortedList);

      clearInteractions(mockAnalyticsService);

      viewModel.sortPokemon(SortType.alphabetical);

      expect(viewModel.currentSort, SortType.alphabetical);
      expect(_displayedPokemon(viewModel), sortedList);

      verify(() => mockAnalyticsService.logSort(sortType: 'alphabetical'))
          .called(1);
    });

    test('deve ordenar pokemons por número E logar analytics', () {
      final sortedList = [mockPokemon1, mockPokemon2, mockPokemon3];
      when(() => mockSortPokemonsUseCase.call(any(), SortType.byNumber))
          .thenReturn(sortedList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(sortedList);
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(sortedList);

      clearInteractions(mockAnalyticsService);

      viewModel.sortPokemon(SortType.byNumber);

      expect(viewModel.currentSort, SortType.byNumber);
      expect(_displayedPokemon(viewModel), sortedList);

      verify(() => mockAnalyticsService.logSort(sortType: 'by_number'))
          .called(1);
    });

    test('deve notificar listeners após ordenação', () {
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);

      int notifyCount = 0;
      viewModel.addListener(() {
        notifyCount++;
      });

      viewModel.sortPokemon(SortType.alphabetical);

      expect(notifyCount, 1);
    });
  });

  group('PokemonsViewModelImpl - filterByType com Analytics', () {
    setUp(() async {
      when(() => mockGetAllPokemonsUseCase.call())
          .thenAnswer((_) async => SuccessResult(value: mockPokemonList));
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      await viewModel.loadPokemon();
    });

    test('deve filtrar pokemons por tipo E logar analytics', () {
      final filteredList = [mockPokemon2];
      when(() => mockFilterByTypeUseCase.call(any(), 'Fire'))
          .thenReturn(filteredList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(filteredList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(filteredList);

      clearInteractions(mockAnalyticsService);

      viewModel.filterByType('Fire');

      expect(viewModel.selectedTypeFilter, 'Fire');
      expect(_displayedPokemon(viewModel), filteredList);

      verify(
        () => mockAnalyticsService.logFilter(
          filterType: 'type',
          filterValue: 'Fire',
        ),
      ).called(1);
    });

    test('deve mostrar todos os pokemons quando tipo for null E NÃO logar analytics', () {
      when(() => mockFilterByTypeUseCase.call(any(), null))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);

      clearInteractions(mockAnalyticsService);

      viewModel.filterByType(null);

      expect(viewModel.selectedTypeFilter, isNull);
      expect(_displayedPokemon(viewModel), mockPokemonList);

      verifyNever(
        () => mockAnalyticsService.logFilter(
          filterType: any(named: 'filterType'),
          filterValue: any(named: 'filterValue'),
        ),
      );
    });

    test('deve notificar listeners após filtrar por tipo', () {
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn([mockPokemon2]);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn([mockPokemon2]);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn([mockPokemon2]);

      int notifyCount = 0;
      viewModel.addListener(() {
        notifyCount++;
      });

      viewModel.filterByType('Fire');

      expect(notifyCount, 1);
    });
  });

  group('PokemonsViewModelImpl - clearFilters com Analytics', () {
    setUp(() async {
      when(() => mockGetAllPokemonsUseCase.call())
          .thenAnswer((_) async => SuccessResult(value: mockPokemonList));
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      await viewModel.loadPokemon();

      final filteredList = [mockPokemon1];
      when(() => mockFilterByTypeUseCase.call(any(), 'Grass'))
          .thenReturn(filteredList);
      when(() => mockSearchPokemonsUseCase.call(any(), 'Bulba'))
          .thenReturn(filteredList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(filteredList);
      viewModel.searchPokemon('Bulba');
      viewModel.filterByType('Grass');
    });

    test('deve limpar todos os filtros, restaurar lista completa E logar analytics', () {
      when(() => mockFilterByTypeUseCase.call(any(), null))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), ''))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);

      clearInteractions(mockAnalyticsService);

      viewModel.clearFilters();

      expect(viewModel.selectedTypeFilter, isNull);
      expect(_displayedPokemon(viewModel), mockPokemonList);

      verify(() => mockAnalyticsService.logFilterCleared()).called(1);
    });

    test('deve notificar listeners após limpar filtros', () {
      when(() => mockFilterByTypeUseCase.call(any(), null))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), ''))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);

      int notifyCount = 0;
      viewModel.addListener(() {
        notifyCount++;
      });

      viewModel.clearFilters();

      expect(notifyCount, 1);
    });
  });

  group('PokemonsViewModelImpl - logPokemonDetailView', () {
    test('deve logar visualização de detalhes do pokemon', () async {
      clearInteractions(mockAnalyticsService);

      await viewModel.logPokemonDetailView(mockPokemon1);

      verify(() => mockAnalyticsService.logPokemonViewFromEntity(mockPokemon1))
          .called(1);
      verify(
        () => mockAnalyticsService.logScreenView(
          screenName: 'Pokemon Detail',
          screenClass: 'PokemonDetailView',
        ),
      ).called(1);
    });
  });

  group('PokemonsViewModelImpl - logEvolutionView', () {
    test('deve logar visualização de evolução', () async {
      clearInteractions(mockAnalyticsService);

      await viewModel.logEvolutionView(mockPokemon1, mockPokemon2);

      verify(
        () => mockAnalyticsService.logEvolutionViewed(
          fromPokemon: 'Bulbasaur',
          toPokemon: 'Charmander',
        ),
      ).called(1);
    });

    test('deve lidar com pokemons sem nome', () async {
      final pokemonWithoutName = PokemonModel(id: 999);

      clearInteractions(mockAnalyticsService);

      await viewModel.logEvolutionView(pokemonWithoutName, mockPokemon1);

      verify(
        () => mockAnalyticsService.logEvolutionViewed(
          fromPokemon: 'Unknown',
          toPokemon: 'Bulbasaur',
        ),
      ).called(1);
    });
  });

  group('PokemonsViewModelImpl - getRelatedPokemon', () {
    setUp(() async {
      when(() => mockGetAllPokemonsUseCase.call())
          .thenAnswer((_) async => SuccessResult(value: mockPokemonList));
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      await viewModel.loadPokemon();
    });

    test('deve retornar pokemons relacionados', () {
      final relatedPokemons = [mockPokemon2, mockPokemon3];
      when(() => mockGetRelatedPokemonsUseCase.call(mockPokemon1, any()))
          .thenReturn(relatedPokemons);

      final result = viewModel.getRelatedPokemon(mockPokemon1);

      expect(result, relatedPokemons);
      verify(
        () => mockGetRelatedPokemonsUseCase.call(mockPokemon1, mockPokemonList),
      ).called(1);
    });

    test(
      'deve retornar lista vazia quando não houver pokemons relacionados',
      () {
        when(
          () =>
              mockGetRelatedPokemonsUseCase.call(mockPokemon1, mockPokemonList),
        ).thenReturn([]);

        final result = viewModel.getRelatedPokemon(mockPokemon1);

        expect(result, isEmpty);
      },
    );
  });

  group('PokemonsViewModelImpl - availableTypes', () {
    test('deve retornar lista vazia quando não houver pokemons carregados', () {
      expect(viewModel.availableTypes, isEmpty);
    });

    test('deve retornar lista de tipos únicos e ordenados', () async {
      when(() => mockGetAllPokemonsUseCase.call())
          .thenAnswer((_) async => SuccessResult(value: mockPokemonList));
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);

      await viewModel.loadPokemon();
      final types = viewModel.availableTypes;

      expect(types, isNotEmpty);
      expect(types.contains('Fire'), true);
      expect(types.contains('Water'), true);
      expect(types.contains('Grass'), true);
      expect(types.contains('Poison'), true);

      final sortedTypes = [...types]..sort();
      expect(types, sortedTypes);
    });
  });

  group('PokemonsViewModelImpl - Filtros combinados', () {
    setUp(() async {
      when(() => mockGetAllPokemonsUseCase.call())
          .thenAnswer((_) async => SuccessResult(value: mockPokemonList));
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      await viewModel.loadPokemon();
    });

    test('deve aplicar busca, filtro por tipo e ordenação juntos', () {
      final filteredByType = [mockPokemon1];
      final searchResult = [mockPokemon1];
      final sortedResult = [mockPokemon1];

      when(() => mockFilterByTypeUseCase.call(any(), 'Grass'))
          .thenReturn(filteredByType);
      when(() => mockSearchPokemonsUseCase.call(filteredByType, 'Bulba'))
          .thenReturn(searchResult);
      when(
        () => mockSortPokemonsUseCase.call(searchResult, SortType.alphabetical),
      ).thenReturn(sortedResult);
      when(() => mockSearchPokemonsUseCase.call(searchResult, any()))
          .thenReturn(sortedResult);

      viewModel.filterByType('Grass');
      viewModel.searchPokemon('Bulba');
      viewModel.sortPokemon(SortType.alphabetical);

      expect(_displayedPokemon(viewModel), sortedResult);
      expect(viewModel.selectedTypeFilter, 'Grass');
      expect(viewModel.currentSort, SortType.alphabetical);
    });

    test('deve manter ordenação após limpar filtros', () {
      when(() => mockFilterByTypeUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSearchPokemonsUseCase.call(any(), any()))
          .thenReturn(mockPokemonList);
      when(() => mockSortPokemonsUseCase.call(any(), SortType.alphabetical))
          .thenReturn(mockPokemonList);

      viewModel.sortPokemon(SortType.alphabetical);
      viewModel.filterByType('Fire');
      viewModel.searchPokemon('Char');

      clearInteractions(mockSortPokemonsUseCase);

      viewModel.clearFilters();

      expect(viewModel.currentSort, SortType.alphabetical);
      expect(viewModel.selectedTypeFilter, isNull);

      verify(
        () => mockSortPokemonsUseCase.call(
          mockPokemonList,
          SortType.alphabetical,
        ),
      ).called(greaterThan(0));
    });
  });
}
