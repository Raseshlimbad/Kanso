import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';

/// One Thinking time question with a free-text answer. Calls [onSave]
/// when the field loses focus.
class ThinkingPromptField extends StatefulWidget {
  const ThinkingPromptField({
    super.key,
    required this.question,
    required this.hint,
    required this.controller,
    required this.onSave,
  });

  final String question;
  final String hint;
  final TextEditingController controller;
  final VoidCallback onSave;

  @override
  State<ThinkingPromptField> createState() => _ThinkingPromptFieldState();
}

class _ThinkingPromptFieldState extends State<ThinkingPromptField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) widget.onSave();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.question.toUpperCase(),
          style: textTheme.labelSmall?.copyWith(
            fontFamily: KansoTypography.inkMonoFamily,
            color: palette.textSecondary,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: KansoSpace.xxs),
        TextField(
          controller: widget.controller,
          focusNode: _focus,
          minLines: 1,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: widget.hint,
            isDense: true,
            filled: true,
            fillColor: palette.bgCard,
            border: OutlineInputBorder(
              borderRadius: KansoRadius.mdAll,
              borderSide: BorderSide(color: palette.borderHairline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: KansoRadius.mdAll,
              borderSide: BorderSide(color: palette.borderHairline),
            ),
          ),
        ),
      ],
    );
  }
}
