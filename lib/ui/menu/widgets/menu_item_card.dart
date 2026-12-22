import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/menu_item.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../cart/product_cart_control.dart';

extension MenuCategoryLabel on MenuCategory {
  String label(AppLocalizations strings) => switch (this) {
    MenuCategory.roll => strings.rolls,
    MenuCategory.pizza => strings.pizza,
    MenuCategory.sushi => strings.sushi,
    MenuCategory.premiumRoll => strings.premiumRolls,
    MenuCategory.wok => strings.wok,
    MenuCategory.poke => strings.poke,
    MenuCategory.sauce => strings.sauces,
    MenuCategory.drink => strings.drinks,
    MenuCategory.hotDish => strings.hotDishes,
    MenuCategory.sashimi => strings.sashimi,
    MenuCategory.salad => strings.salads,
    MenuCategory.set => strings.sets,
  };
}

class MenuItemCard extends StatelessWidget {
  const MenuItemCard({required this.item, super.key});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final colors = theme.colorScheme;
    final compact = MediaQuery.sizeOf(context).width <= 620;

    final titleStyle = theme.textTheme.titleMedium!.copyWith(height: 1.3);
    final titleHeight =
        MediaQuery.textScalerOf(context).scale(titleStyle.fontSize!) * 2.6;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            context.pushNamed('product', pathParameters: {'id': item.id}),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: compact ? 1.4 : 1.85,
              child: Image.asset(
                item.imageAsset,
                fit: BoxFit.cover,
                cacheWidth: 480,
                excludeFromSemantics: true,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(compact ? 10 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: titleHeight,
                    child: Text(
                      item.nameFor(language),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle,
                      strutStyle: StrutStyle.fromTextStyle(
                        titleStyle,
                        forceStrutHeight: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ProductCartControl(item: item),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
