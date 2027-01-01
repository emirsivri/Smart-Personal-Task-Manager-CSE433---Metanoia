/// The states of the client (SDD Figure 11).
enum ClientLifecycleState {
  /// The database is being opened.
  starting,

  /// There is no account on this device yet.
  firstRun,

  /// The session of the last start is being looked up.
  unlocking,

  /// The user has to sign in, or can continue offline.
  signedOut,

  /// Signed in, and the server was reachable last time.
  signedInOnline,

  /// Signed in, but the server cannot be reached.
  signedInOffline,

  /// The user works on this device without signing in. Nothing is synchronized.
  localOnly,

  /// The database cannot be opened.
  recovering;

  bool get isSignedIn => this == signedInOnline || this == signedInOffline;

  /// Whether the user can work with their data.
  bool get isUnlocked => isSignedIn || this == localOnly;
}
