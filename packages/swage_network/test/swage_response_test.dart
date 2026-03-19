import 'package:flutter_test/flutter_test.dart';
import 'package:swage_network/swage_network.dart';

void main() {
  group('SwageResponseMeta', () {
    test('calculates totalPages correctly', () {
      final meta = SwageResponseMeta(total: 100, page: 1, perPage: 10);
      expect(meta.totalPages, 10);
      expect(meta.hasNextPage, true);
    });

    test('hasNextPage false on last page', () {
      final meta = SwageResponseMeta(total: 20, page: 2, perPage: 10);
      expect(meta.hasNextPage, false);
    });

    test('fromJson parses correctly', () {
      final meta = SwageResponseMeta.fromJson({
        'total': 50,
        'page': 3,
        'per_page': 10,
      });
      expect(meta.total, 50);
      expect(meta.page, 3);
      expect(meta.totalPages, 5);
    });
  });

  group('SwageResponse', () {
    test('fromJson unwraps the envelope and parses meta', () {
      final response = SwageResponse<Map<String, dynamic>>.fromJson(
        {
          'data': {'id': 1, 'name': 'Kim'},
          'message': 'ok',
          'success': true,
          'meta': {
            'total': 1,
            'page': 1,
            'per_page': 10,
          },
        },
        (json) => json as Map<String, dynamic>,
      );

      expect(response.data['name'], 'Kim');
      expect(response.message, 'ok');
      expect(response.success, true);
      expect(response.meta, isNotNull);
      expect(response.meta!.totalPages, 1);
    });
  });
}


