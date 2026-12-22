import 'package:material_ui/material_ui.dart';

class KimonoPage extends StatelessWidget {
  const KimonoPage({required this.children, this.maxWidth = 940, super.key});

  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) => ListView(
          padding: EdgeInsets.fromLTRB(
            constraints.maxWidth <= 620 ? 16 : 24,
            constraints.maxWidth <= 620 ? 12 : 24,
            constraints.maxWidth <= 620 ? 16 : 24,
            24,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class KimonoPageHeading extends StatelessWidget {
  const KimonoPageHeading({
    required this.title,
    this.backLabel,
    this.onBack,
    super.key,
  });

  final String title;
  final String? backLabel;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge;
    if (onBack == null) return Text(title, style: style);
    return Row(
      children: [
        IconButton(
          tooltip: backLabel,
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
          color: Theme.of(context).colorScheme.primary,
        ),
        Expanded(
          child: Text(title, style: style, textAlign: TextAlign.center),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}
