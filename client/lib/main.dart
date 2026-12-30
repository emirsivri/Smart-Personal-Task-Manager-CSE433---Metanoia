import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const SptmApp());
}

/// Root widget of the Smart Personal Task Manager client.
class SptmApp extends StatelessWidget {
  const SptmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Personal Task Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const _PlaceholderHome(),
    );
  }
}

/// Stands in for the navigation shell until Task 1.5.
class _PlaceholderHome extends StatelessWidget {
  const _PlaceholderHome();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('SPTM')));
  }
}
