import 'package:bloc_test/bloc_test.dart';
import 'package:cave_x/core/errors/failures.dart';
import 'package:cave_x/features/catalog/domain/entities/home_sections_entity.dart';
import 'package:cave_x/features/catalog/domain/entities/product_entity.dart';
import 'package:cave_x/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:cave_x/features/catalog/presentation/cubit/catalog_cubit.dart';
import 'package:cave_x/features/catalog/presentation/cubit/catalog_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCatalogRepository extends Mock implements CatalogRepository {}

void main() {
  late MockCatalogRepository mockRepository;
  late CatalogCubit catalogCubit;

  const tProduct = ProductEntity(
    id: 1,
    uuid: 'uuid-1',
    slug: 'asus-rtx-4080-super',
    sku: 'GPU-4080S',
    name: 'ASUS ROG Strix RTX 4080 Super',
    nameEn: 'ASUS ROG Strix RTX 4080 Super',
    nameAr: 'كارت شاشة أسوس روج ستريكس 4080 سوبر',
    basePricePiastres: 5600000,
    salePricePiastres: 4999900,
    effectivePricePiastres: 4999900,
  );

  const tHomeSections = HomeSectionsEntity(
    serverTime: '2026-11-30T17:00:00Z',
    flashDeals: [tProduct],
    categories: [],
    topSellers: [tProduct],
    caveOriginals: [],
  );

  setUp(() {
    mockRepository = MockCatalogRepository();
    catalogCubit = CatalogCubit(repository: mockRepository);
  });

  tearDown(() {
    catalogCubit.close();
  });

  group('CatalogCubit Tests', () {
    test('initial state is CatalogInitial', () {
      expect(catalogCubit.state, equals(CatalogInitial()));
    });

    blocTest<CatalogCubit, CatalogState>(
      'emits [CatalogLoading, HomeSectionsLoaded] when fetchHomeSections succeeds',
      build: () {
        when(() => mockRepository.getHomeSections())
            .thenAnswer((_) async => tHomeSections);
        return catalogCubit;
      },
      act: (cubit) => cubit.fetchHomeSections(),
      expect: () => [
        CatalogLoading(),
        const HomeSectionsLoaded(tHomeSections),
      ],
    );

    blocTest<CatalogCubit, CatalogState>(
      'emits [CatalogLoading, CatalogError] when fetchHomeSections fails',
      build: () {
        when(() => mockRepository.getHomeSections())
            .thenThrow(const ServerFailure('Server error', 500));
        return catalogCubit;
      },
      act: (cubit) => cubit.fetchHomeSections(),
      expect: () => [
        CatalogLoading(),
        const CatalogError('Server error'),
      ],
    );

    blocTest<CatalogCubit, CatalogState>(
      'emits [CatalogLoading, ProductListLoaded] when fetchProducts succeeds',
      build: () {
        when(() => mockRepository.getProducts(
              page: 1,
              perPage: 15,
            )).thenAnswer((_) async => (
              products: [tProduct],
              currentPage: 1,
              lastPage: 1,
              total: 1,
            ));
        return catalogCubit;
      },
      act: (cubit) => cubit.fetchProducts(),
      expect: () => [
        CatalogLoading(),
        const ProductListLoaded(
          products: [tProduct],
          currentPage: 1,
          lastPage: 1,
          total: 1,
        ),
      ],
    );

    blocTest<CatalogCubit, CatalogState>(
      'emits [CatalogLoading, ProductDetailLoaded] when fetchProductDetail succeeds',
      build: () {
        when(() => mockRepository.getProductDetail('asus-rtx-4080-super'))
            .thenAnswer((_) async => tProduct);
        return catalogCubit;
      },
      act: (cubit) => cubit.fetchProductDetail('asus-rtx-4080-super'),
      expect: () => [
        CatalogLoading(),
        const ProductDetailLoaded(tProduct),
      ],
    );

    blocTest<CatalogCubit, CatalogState>(
      'emits [CatalogLoading, ProductDetailLoaded] when scanBarcode succeeds',
      build: () {
        when(() => mockRepository.byBarcode('471138743128'))
            .thenAnswer((_) async => tProduct);
        return catalogCubit;
      },
      act: (cubit) => cubit.scanBarcode('471138743128'),
      expect: () => [
        CatalogLoading(),
        const ProductDetailLoaded(tProduct),
      ],
    );
  });
}
