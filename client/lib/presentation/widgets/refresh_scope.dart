import 'package:flutter/widgets.dart';

/// Tells the views below it to load their data again, by changing [revision].
/// Needed when other devices have changed the data, which the facades cannot
/// announce.
class RefreshScope extends InheritedWidget {
  const RefreshScope({super.key, required this.revision, required super.child});

  final int revision;

  /// Returns the current revision. The caller is notified when it changes.
  static int of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RefreshScope>()?.revision ?? 0;

  @override
  bool updateShouldNotify(RefreshScope oldWidget) =>
      revision != oldWidget.revision;
}
