import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models/cart.dart';
import '../../l10n/generated/app_localizations.dart';

import 'package:go_router/go_router.dart';

import '../core/ui/kimono_page.dart';
import '../core/ui/kimono_panel.dart';
import '../core/ui/item_stepper.dart';
import '../core/ui/money_text.dart';
import 'cubit/cart_cubit.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartCubit>().state;
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return KimonoPage(
      maxWidth: 620,
      children: [
        KimonoPageHeading(title: strings.cart),
        const SizedBox(height: 16),
        if (cart.isEmpty) ...[
          Text(strings.cartEmpty),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.goNamed('menu'),
            child: Text(strings.viewMenu),
          ),
        ] else ...[
          KimonoPanel(
            child: Column(
              children: [
                for (final (index, line) in cart.lines.indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  _CartItem(key: ValueKey(line.item.id), line: line),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          KimonoPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(strings.foodSubtotal)),
                    const SizedBox(width: 8),
                    Text(
                      formatAmd(context, cart.totalAmd),
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
                FilledButton(
                  onPressed: () => context.goNamed('checkout'),
                  child: Text(strings.checkout),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CartItem extends StatelessWidget {
  const _CartItem({required this.line, super.key});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final cart = context.read<CartCubit>();
    final item = line.item;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              item.imageAsset,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 2,
              children: [
                Text(
                  item.nameFor(Localizations.localeOf(context).languageCode),
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(formatAmd(context, line.totalAmd)),
                    ItemStepper(
                      quantity: line.quantity,
                      addLabel:
                          '${strings.addToCart} · ${item.nameFor(Localizations.localeOf(context).languageCode)}',
                      removeLabel:
                          '${strings.removeOne} · ${item.nameFor(Localizations.localeOf(context).languageCode)}',
                      onAdd: () => cart.add(item),
                      onRemove: () => cart.removeOne(item.id),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
