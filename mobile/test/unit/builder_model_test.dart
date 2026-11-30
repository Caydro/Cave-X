import 'package:cave_x/features/pc_builder/data/models/builder_component_model.dart';
import 'package:cave_x/features/pc_builder/data/models/compatibility_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PC Builder Models Tests', () {
    test('BuilderComponentModel parses correctly from API JSON', () {
      final json = {
        'id': 2,
        'uuid': 'cpu-uuid-7800',
        'slug': 'amd-ryzen-7-7800x3d',
        'sku': 'CPU-AMD-7800X3D',
        'name_en': 'AMD Ryzen 7 7800X3D Gaming Processor',
        'name_ar': 'معالج ألعاب رايزن 7 7800X3D',
        'base_price_piastres': 2250000,
        'sale_price_piastres': 2099900,
        'is_in_stock': true,
        'primary_image': 'https://images.unsplash.com/cpu.jpg',
        'brand': {'name': 'AMD', 'slug': 'amd'},
        'category': {'name_en': 'Processors (CPU)', 'slug': 'processors-cpu'},
        'attributes': {
          'socket': {'value': 'AM5', 'unit': null},
          'tdp_watts': {'value': '120', 'unit': 'W'},
        },
      };

      final model = BuilderComponentModel.fromJson(json);

      expect(model.id, equals(2));
      expect(model.sku, equals('CPU-AMD-7800X3D'));
      expect(model.effectivePricePiastres, equals(2099900));
      expect(model.priceInEgp, equals(20999.0));
      expect(model.getAttribute('socket'), equals('AM5'));
      expect(model.getAttribute('tdp_watts'), equals('120'));
      expect(model.brandName, equals('AMD'));
      expect(model.categoryName, equals('Processors (CPU)'));
      expect(model.isInStock, isTrue);
    });

    test('CompatibilityResultModel parses checks and power metrics', () {
      final json = {
        'is_compatible': true,
        'total_price_piastres': 3519900,
        'total_tdp_watts': 440,
        'recommended_psu_watts': 650,
        'psu_load_percentage': 56,
        'populated_slots_count': 4,
        'checks': [
          {
            'key': 'socket',
            'status': 'pass',
            'title': 'Socket Match: AM5',
            'description': 'Ryzen 7 7800X3D supported by ROG B650E.',
          },
          {
            'key': 'power',
            'status': 'pass',
            'title': 'Power Reserve Cleared',
            'description': '850W Gold PSU leaves +410W headroom.',
          },
        ],
      };

      final model = CompatibilityResultModel.fromJson(json);

      expect(model.isCompatible, isTrue);
      expect(model.totalPriceInEgp, equals(35199.0));
      expect(model.totalTdpWatts, equals(440));
      expect(model.recommendedPsuWatts, equals(650));
      expect(model.psuLoadPercentage, equals(56));
      expect(model.populatedSlotsCount, equals(4));
      expect(model.checks.length, equals(2));
      expect(model.checks[0].isPass, isTrue);
      expect(model.checks[0].title, equals('Socket Match: AM5'));
    });
  });
}
