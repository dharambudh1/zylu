import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_frontend/core/cache/ttl_cache.dart';
import 'package:zylu_frontend/core/utils/json_parsers.dart';
import 'package:zylu_frontend/core/utils/validators.dart';
import 'package:zylu_frontend/data/models/employee_json_isolate.dart';
import 'package:zylu_frontend/presentation/widgets/platform_back_button.dart';

import '../helpers/test_fixtures.dart';

void main() {
  test(
    'TtlCache handles hit, miss, TTL expiration, eviction, and invalidation',
    () async {
      var now = DateTime.utc(2026, 12, 22, 10);
      final cache = TtlCache<String>(
        defaultTtl: const Duration(seconds: 30),
        maxEntries: 2,
        clock: () => now,
      );

      expect(cache.get('missing'), isNull);
      expect(cache.misses, 1);

      cache.put('k1', 'v1');
      cache.put('k2', 'v2');
      expect(cache.get('k1'), 'v1');
      expect(cache.hits, 1);

      // Evicts oldest when exceeding maxEntries.
      cache.put('k3', 'v3');
      expect(cache.length, 2);
      expect(cache.get('k1'), isNull);

      // TTL expiry causes miss.
      now = now.add(const Duration(seconds: 31));
      expect(cache.get('k2'), isNull);

      var loaded = 0;
      final val = await cache.getOrLoad('stats', () async => 's${++loaded}');
      expect(val, 's1');
      expect(await cache.getOrLoad('stats', () async => 's${++loaded}'), 's1');
      expect(loaded, 1);

      cache.invalidatePrefix('st');
      expect(cache.get('stats'), isNull);
    },
  );

  test('JsonParsers trims strings and handles malformed types safely', () {
    final map = <String, dynamic>{
      'name': '  Asha  ',
      'empty': '   ',
      'count': '42',
      'bad_count': 'oops',
      'flag': 'true',
      'date': '2024-05-01',
      'bad_date': 'not-a-date',
      'nested': '{"a": "  b  "}',
      'tags': <dynamic>[' eng ', '', null, 'lead'],
    };

    expect(JsonParsers.readString(map, 'name'), 'Asha');
    expect(JsonParsers.readOptionalString(map, 'empty'), isNull);
    expect(JsonParsers.readInt(map, 'count'), 42);
    expect(JsonParsers.readInt(map, 'bad_count', fallback: 7), 7);
    expect(JsonParsers.readOptionalBool(map, 'flag'), isTrue);
    expect(
      JsonParsers.readOptionalDateOnly(map, 'date'),
      DateTime.utc(2024, 5),
    );
    expect(JsonParsers.readOptionalDateOnly(map, 'bad_date'), isNull);
    expect(JsonParsers.readStringMap(map['nested'])['a'], 'b');
    expect(JsonParsers.readStringList(map['tags']), <String>['eng', 'lead']);
    expect(JsonParsers.encodeOptionalMap(<String, String>{}), isNull);
    expect(
      JsonParsers.encodeOptionalMap(<String, String>{'a': '1'}),
      '{"a":"1"}',
    );
  });

  test('FormValidators validates all employee fields strictly with trim', () {
    expect(FormValidators.isValidEmployeeCode('  zyl-001  '), isTrue);
    expect(FormValidators.isValidEmployeeCode('a'), isFalse);
    expect(FormValidators.isValidName('  Asha  '), isTrue);
    expect(FormValidators.isValidName('   '), isFalse);
    expect(FormValidators.isValidDesignation('  Lead  '), isTrue);
    expect(FormValidators.isValidDesignation('X'), isFalse);
    expect(FormValidators.isValidDepartment('  Eng  '), isTrue);
    expect(FormValidators.isValidDepartment('E'), isFalse);
    expect(FormValidators.isValidOptionalLocation('  Bengaluru  '), isTrue);
    expect(FormValidators.isValidOptionalLocation('A'), isFalse);
    expect(FormValidators.isValidOptionalNotes('ok'), isTrue);
    expect(FormValidators.isValidOptionalNotes('a' * 1001), isFalse);
    expect(FormValidators.isValidExperienceMonths(0), isTrue);
    expect(FormValidators.isValidExperienceMonths(1201), isFalse);
    expect(FormValidators.isValidExperienceMonths(null), isFalse);
  });

  test(
    'decodeEmployeePage parses via sync path and compute() isolate',
    () async {
      final items = List<Map<String, dynamic>>.generate(
        12,
        (i) =>
            buildEmployeeJson(buildTestEmployee(id: 'iso-$i', code: 'ZYL-$i')),
      );
      final body = <String, dynamic>{
        'data': items,
        'meta': <String, dynamic>{
          'current_page': 1,
          'last_page': 1,
          'per_page': 15,
          'total': 12,
        },
      };
      final result = await decodeEmployeePage(body);
      expect(result.items.length, 12);
      expect(result.total, 12);
    },
  );

  testWidgets('PlatformBackButton invokes pop callback on tap', (tester) async {
    var popped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            leading: PlatformBackButton(onPressed: () => popped = true),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(PlatformBackButton));
    expect(popped, isTrue);
  });
}
