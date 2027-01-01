import 'dart:async';

/// Knows whether the device has a network connection.
abstract interface class ConnectivityMonitor {
  bool isOnline();

  /// Emits whenever the connection is lost or restored.
  Stream<bool> get onConnectivityChanged;
}

/// Assumes that the device is online until it is told otherwise. Requests that
/// fail are noticed anyway.
class DefaultConnectivityMonitor implements ConnectivityMonitor {
  DefaultConnectivityMonitor({this._isOnline = true});

  bool _isOnline;
  final _changes = StreamController<bool>.broadcast();

  @override
  bool isOnline() => _isOnline;

  @override
  Stream<bool> get onConnectivityChanged => _changes.stream;

  void setOnline(bool isOnline) {
    if (isOnline != _isOnline) {
      _isOnline = isOnline;
      _changes.add(isOnline);
    }
  }
}
