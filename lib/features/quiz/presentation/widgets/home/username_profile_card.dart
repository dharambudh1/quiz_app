import 'package:material_ui/material_ui.dart';

import '../../state/quiz_states.dart';

/// Stateless username editor card backed by [UsernameNotifier] and a
/// Riverpod-managed [TextEditingController].
class UsernameProfileCard extends StatelessWidget {
  const UsernameProfileCard({
    super.key,
    required this.controller,
    required this.usernameState,
    required this.onChanged,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final UsernameState usernameState;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Learner Profile',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    textInputAction: TextInputAction.done,
                    onChanged: onChanged,
                    onSubmitted: (_) => onSubmit(),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person_outline),
                      labelText: 'Username',
                      hintText: 'Enter 2–24 characters',
                      errorText: usernameState.validation.errorText,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: FilledButton.tonal(
                    onPressed: onSubmit,
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
