/// Persistence access for entities of type [T].
///
/// [F] is the type of the filter that [findAll] accepts.
abstract interface class Repository<T, F> {
  /// Returns null for unknown ids and, by default, for deleted entities.
  Future<T?> findById(String id, {bool includeDeleted = false});

  Future<List<T>> findAll({F? filter, bool includeDeleted = false});

  /// Creates or replaces [entity].
  Future<void> save(T entity);

  /// Marks the entity as deleted. Does nothing if there is no such entity.
  Future<void> delete(String id);
}
