import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sushi_kimono/data/repositories/asset_menu_repository.dart';
import 'package:sushi_kimono/domain/models/menu_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads all 229 menu entries and decodes every photo', () async {
    final items = await AssetMenuRepository(bundle: rootBundle).loadMenu();
    expect(items, hasLength(229));
    expect(
      items.map((item) => item.category).toSet(),
      MenuCategory.values.toSet(),
    );
    expect(items.map((item) => item.id).toSet(), hasLength(229));

    final fujiyama = items.singleWhere((item) => item.name == 'Fujiyama Set');
    expect(fujiyama.priceAmd, 10500);
    expect(fujiyama.nameFor('ru'), 'Сет Фудзияма');
    expect(fujiyama.nameFor('hy'), isNot(fujiyama.name));
    expect(fujiyama.category, MenuCategory.set);

    for (final item in items) {
      expect(item.sourceUrl.host, 'kimono.am');
      expect(item.localizedNames.keys, unorderedEquals(['ru', 'hy']));
      final bytes = await rootBundle.load(item.imageAsset);
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        targetWidth: 48,
      );
      try {
        final frame = await codec.getNextFrame();
        expect(frame.image.height, greaterThan(0), reason: item.id);
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
    }
  });

  test('rejects duplicate IDs in the bundled list', () async {
    final repository = AssetMenuRepository(
      bundle: _CatalogBundle([_item, _item]),
    );

    await expectLater(
      repository.loadMenu(),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('Duplicate menu item ID: sample-roll'),
        ),
      ),
    );
  });

  test('rejects a fractional AMD price', () async {
    final repository = AssetMenuRepository(
      bundle: _CatalogBundle([
        {..._item, 'priceAmd': 3500.50},
      ]),
    );

    await expectLater(repository.loadMenu(), throwsFormatException);
  });
}

const _item = {
  'id': 'sample-roll',
  'name': 'Sample roll',
  'category': 'roll',
  'priceAmd': 3500,
  'imageAsset': 'assets/images/sample-roll.webp',
  'sourceUrl': 'https://kimono.am/menu',
};

class _CatalogBundle extends CachingAssetBundle {
  _CatalogBundle(this.catalog);

  final List<Map<String, Object>> catalog;

  @override
  Future<ByteData> load(String key) async {
    return ByteData.sublistView(
      Uint8List.fromList(utf8.encode(jsonEncode(catalog))),
    );
  }
}
