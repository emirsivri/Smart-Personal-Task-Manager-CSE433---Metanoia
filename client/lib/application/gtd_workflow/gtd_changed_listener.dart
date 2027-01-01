/// Lets views react to changes that `TaskChangedListener` does not announce.
abstract interface class GtdChangedListener {
  /// Called after InboxItems, Contexts or their assignment to Tasks changed.
  void onGtdChanged();
}
