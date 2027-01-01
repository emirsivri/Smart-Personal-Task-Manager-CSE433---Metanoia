import 'package:material_ui/material_ui.dart';

/// A single number with its meaning.
class FigureCard extends StatelessWidget {
  const FigureCard({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(label, style: textTheme.bodySmall),
              Text(value, style: textTheme.headlineSmall),
            ],
          ),
        ),
      ),
    );
  }
}
