/// A request that `MissionManager` rejected without changing anything.
sealed class MissionException implements Exception {
  const MissionException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// A required text is empty (UC-1 3a).
class MissionValidationException extends MissionException {
  const MissionValidationException(super.message);
}

/// The user has no Mission Statement yet.
class MissionNotFoundException extends MissionException {
  const MissionNotFoundException()
    : super('Create a Mission Statement before adding Focus Areas.');
}

class FocusAreaNotFoundException extends MissionException {
  const FocusAreaNotFoundException(this.focusAreaId)
    : super('This Focus Area does not exist.');

  final String focusAreaId;
}

/// Active tasks are still linked to the Focus Area (UC-1 4a).
class FocusAreaInUseException extends MissionException {
  const FocusAreaInUseException(this.focusAreaId, this.activeTaskCount)
    : super(
        'Reassign or complete the active tasks linked to this Focus Area '
        'first ($activeTaskCount).',
      );

  final String focusAreaId;
  final int activeTaskCount;
}
