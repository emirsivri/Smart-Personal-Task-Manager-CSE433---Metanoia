/// The place, tool or situation that a Task requires, such as `@home`.
class Context {
  const Context({required this.id, required this.name});

  final String id;

  /// Unique per user, ignoring case.
  final String name;
}
