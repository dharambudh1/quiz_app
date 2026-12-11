import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/providers.dart';
import '../state/quiz_states.dart';

/// Manages username draft, validation rules, and persistent profile updates.
class UsernameNotifier extends Notifier<UsernameState> {
  @override
  UsernameState build() {
    final saved = ref.read(storageServiceProvider).readUsername();
    return UsernameState(
      savedName: saved,
      draft: saved,
      validation: const UsernameValid(),
    );
  }

  void updateDraft(String value) {
    final trimmed = value.trim();
    final validation =
        trimmed.isEmpty ? const UsernameValid() : _validate(trimmed);
    state = state.copyWith(draft: value, validation: validation);
  }

  UsernameValidation _validate(String trimmed) {
    if (trimmed.isEmpty) {
      return const UsernameInvalid('Enter a username before saving.');
    }
    if (trimmed.length < AppConstants.minUsernameLength) {
      return const UsernameInvalid('Username must be at least 2 characters.');
    }
    if (trimmed.length > AppConstants.maxUsernameLength) {
      return const UsernameInvalid('Username must be 24 characters or fewer.');
    }
    if (!AppConstants.usernamePattern.hasMatch(trimmed)) {
      return const UsernameInvalid(
        'Use only letters, numbers, spaces, _ or -.',
      );
    }
    return const UsernameValid();
  }

  Future<UsernameSaveOutcome> submitUsername() async {
    final trimmed = state.draft.trim();
    final validation = _validate(trimmed);
    if (validation is UsernameInvalid) {
      state = state.copyWith(validation: validation);
      return UsernameSaveFailure(validation.message);
    }

    await ref.read(storageServiceProvider).writeUsername(trimmed);
    if (!ref.mounted) return UsernameSaveSuccess(trimmed);

    state = UsernameState(
      savedName: trimmed,
      draft: trimmed,
      validation: const UsernameValid(),
    );
    return UsernameSaveSuccess(trimmed);
  }
}
