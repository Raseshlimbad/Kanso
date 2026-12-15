import 'package:material_ui/material_ui.dart';

import '../theme/kanso_tokens.dart';

/// Small uppercase-style label that introduces a group of content, with an
/// optional trailing action (e.g. "See all"). Marked as a heading for
/// TalkBack so users can jump between sections.
class KansoSectionHeader extends StatelessWidget {
  const KansoSectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: KansoSpace.xxs),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.labelSmall),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
