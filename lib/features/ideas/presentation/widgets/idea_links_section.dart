import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_appearance.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../domain/idea_card.dart';
import '../../domain/idea_platform.dart';

/// "Connects to": linked tickets as chips, and "+ link" to pick more.
class IdeaLinksSection extends StatelessWidget {
  const IdeaLinksSection({
    super.key,
    required this.idea,
    required this.allIdeas,
    required this.numbers,
    required this.onOpen,
    required this.onChanged,
  });

  final IdeaCard idea;
  final List<IdeaCard> allIdeas;
  final Map<String, int> numbers;
  final ValueChanged<IdeaCard> onOpen;
  final ValueChanged<List<String>> onChanged;

  Future<void> _pick(BuildContext context) async {
    final others =
        allIdeas
            .where((i) => i.id != idea.id && i.stage != IdeaStage.letGo)
            .toList();
    final picked = await showKansoSheet<List<String>>(
      context: context,
      title: 'Connect to…',
      builder:
          (_) => _LinkPicker(
            ideas: others,
            numbers: numbers,
            initial: idea.linkedIdeaIds.toSet(),
          ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final linked = [
      for (final id in idea.linkedIdeaIds) ...allIdeas.where((i) => i.id == id),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'CONNECTS TO',
          style: textTheme.labelSmall?.copyWith(
            fontFamily: KansoTypography.inkMonoFamily,
            color: palette.textSecondary,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: KansoSpace.xxs),
        Wrap(
          spacing: KansoSpace.xs,
          runSpacing: KansoSpace.xs,
          children: [
            for (final other in linked)
              ActionChip(
                label: Text(
                  'No. ${formatTicketNumber(numbers[other.id] ?? 0)} '
                  '${other.title}',
                  overflow: TextOverflow.ellipsis,
                ),
                onPressed: () => onOpen(other),
              ),
            ActionChip(
              avatar: const Icon(Icons.add_rounded, size: KansoIconSize.sm),
              label: const Text('Link'),
              onPressed: () => _pick(context),
            ),
          ],
        ),
      ],
    );
  }
}

class _LinkPicker extends StatefulWidget {
  const _LinkPicker({
    required this.ideas,
    required this.numbers,
    required this.initial,
  });

  final List<IdeaCard> ideas;
  final Map<String, int> numbers;
  final Set<String> initial;

  @override
  State<_LinkPicker> createState() => _LinkPickerState();
}

class _LinkPickerState extends State<_LinkPicker> {
  late final Set<String> _selected = {...widget.initial};

  @override
  Widget build(BuildContext context) {
    if (widget.ideas.isEmpty) {
      return const Text('Dump a few more ideas first, then connect them.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final idea in widget.ideas)
          CheckboxListTile(
            value: _selected.contains(idea.id),
            title: Text(idea.title),
            subtitle: Text(
              'No. ${formatTicketNumber(widget.numbers[idea.id] ?? 0)} · '
              '${idea.stage.label}',
            ),
            onChanged:
                (on) => setState(
                  () =>
                      on == true
                          ? _selected.add(idea.id)
                          : _selected.remove(idea.id),
                ),
          ),
        const SizedBox(height: KansoSpace.sm),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selected.toList()),
          child: const Text('Save links'),
        ),
      ],
    );
  }
}
