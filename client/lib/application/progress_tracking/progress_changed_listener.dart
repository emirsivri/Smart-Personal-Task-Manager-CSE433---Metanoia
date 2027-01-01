/// Lets views keep progress totals and reports up to date.
abstract interface class ProgressChangedListener {
  /// Called after TimeSpentEntries or Tasks changed.
  void onProgressChanged();
}
