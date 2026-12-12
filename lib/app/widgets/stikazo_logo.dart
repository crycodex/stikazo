import 'package:material_ui/material_ui.dart';

/// Símbolo de Stikazo: sticker redondo que se despega, con ecualizador.
class StikazoMark extends StatelessWidget {
  const new({super.key, this.size = 32});

  final double size;

  static const asset = 'assets/brand/stikazo-mark-green.png';

  @override
  Widget build(BuildContext context) => Image.asset(
    asset,
    width: size,
    height: size,
    semanticLabel: 'Stikazo',
    filterQuality: FilterQuality.medium,
  );
}

/// Símbolo + nombre, para el AppBar.
class StikazoLockup extends StatelessWidget {
  const new({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).appBarTheme.titleTextStyle;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: StikazoMark(size: size)),
        SizedBox(width: size * 0.3),
        Text('Stikazo', style: style?.copyWith(letterSpacing: -0.4)),
      ],
    );
  }
}

/// Estado vacío con el logo y una llamada a la acción.
class EmptyState extends StatelessWidget {
  const new({
    required this.title,
    required this.body,
    super.key,
    this.action,
  });

  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const StikazoMark(size: 96),
          const SizedBox(height: 20),
          Text(
            title,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ),
    );
  }
}
