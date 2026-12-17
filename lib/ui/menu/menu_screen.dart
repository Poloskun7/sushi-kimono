import 'package:material_ui/material_ui.dart';

import '../../domain/models/menu_item.dart';
import '../../l10n/generated/app_localizations.dart';
import '../core/ui/kimono_page.dart';
import 'widgets/catalog_content.dart';
import 'widgets/menu_grid.dart';
import 'widgets/menu_item_card.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  static const _pageSize = 24;

  MenuCategory? _category;
  int _visibleCount = _pageSize;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;

    return CatalogContent(
      builder: (items) {
        final filtered = _category == null
            ? items
            : items.where((item) => item.category == _category);

        final visible = filtered.take(_visibleCount).toList();
        final hasMore = filtered.length > visible.length;
        return KimonoPage(
          children: [
            Text(
              strings.menu,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: [
                  for (final category in [null, ...MenuCategory.values])
                    ChoiceChip(
                      label: Text(
                        category?.label(strings) ?? strings.allDishes,
                      ),
                      selected: category == _category,
                      onSelected: (_) => setState(() {
                        _category = category;
                        _visibleCount = _pageSize;
                      }),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (filtered.isEmpty)
              Text(strings.menuEmpty)
            else
              MenuGrid(items: visible),
            if (hasMore) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => setState(() => _visibleCount += _pageSize),
                child: Text(strings.loadMore),
              ),
            ],
          ],
        );
      },
    );
  }
}
