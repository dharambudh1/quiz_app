/// Sealed username validation state (no loose booleans).
sealed class UsernameValidation {
  const UsernameValidation();

  String? get errorText;
}

final class UsernameValid extends UsernameValidation {
  const UsernameValid();

  @override
  String? get errorText => null;
}

final class UsernameInvalid extends UsernameValidation {
  const UsernameInvalid(this.message);

  final String message;

  @override
  String? get errorText => message;
}

class UsernameState {
  const UsernameState({
    required this.savedName,
    required this.draft,
    required this.validation,
  });

  final String savedName;
  final String draft;
  final UsernameValidation validation;

  UsernameState copyWith({
    String? savedName,
    String? draft,
    UsernameValidation? validation,
  }) {
    return UsernameState(
      savedName: savedName ?? this.savedName,
      draft: draft ?? this.draft,
      validation: validation ?? this.validation,
    );
  }
}

sealed class UsernameSaveOutcome {
  const UsernameSaveOutcome();
}

final class UsernameSaveSuccess extends UsernameSaveOutcome {
  const UsernameSaveSuccess(this.username);
  final String username;
}

final class UsernameSaveFailure extends UsernameSaveOutcome {
  const UsernameSaveFailure(this.message);
  final String message;
}
