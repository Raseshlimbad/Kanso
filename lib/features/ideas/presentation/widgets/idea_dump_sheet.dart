import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/feel/kanso_feel.dart';
import '../../../../core/launch/kanso_launch_action.dart';
import '../../../../core/reminders/kanso_reminders.dart';
import '../../../../core/router/kanso_routes.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_dyes.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../domain/idea_card.dart';
import '../controllers/ideas_controller.dart';
import 'idea_stage_style.dart';
import 'idea_ticket_tile.dart';

const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// "Dump it here": the fastest way to save an idea. A title is enough;
/// Thinking time helps it grow later.
///
/// [sharedText] (from another app's share menu) fills the title, and the
/// note too when it is long.
Future<void> showIdeaDumpSheet(BuildContext context, {String sharedText = ''}) {
  return showKansoSheet<void>(
    context: context,
    title: 'Dump it here',
    builder: (_) => IdeaDumpSheet(sharedText: sharedText),
  );
}

class IdeaDumpSheet extends ConsumerStatefulWidget {
  const IdeaDumpSheet({super.key, this.sharedText = ''});

  final String sharedText;

  @override
  ConsumerState<IdeaDumpSheet> createState() => _IdeaDumpSheetState();
}

class _IdeaDumpSheetState extends ConsumerState<IdeaDumpSheet> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  IdeaHeadspace _headspace = IdeaHeadspace.none;
  IdeaCard? _dumped;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final shared = splitSharedText(widget.sharedText);
    _title.text = shared.title;
    _note.text = shared.note;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _dump() async {
    final title = _title.text.trim();
    if (title.isEmpty || _saving) return;
    setState(() => _saving = true);
    final feel = ref.read(kansoFeelProvider.notifier);
    unawaited(feel.play(KansoSound.paper));
    final card = await ref
        .read(ideasControllerProvider.notifier)
        .createIdea(
          title: title,
          content: _note.text.trim(),
          colorHex: '#5E8F32',
          tags: const [],
          isPinned: false,
          headspace: _headspace,
        );
    unawaited(feel.play(KansoSound.stamp));
    if (!mounted) return;
    setState(() {
      _dumped = card;
      _saving = false;
    });
  }

  void _again() {
    _title.clear();
    _note.clear();
    setState(() {
      _dumped = null;
      _headspace = IdeaHeadspace.none;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dumped = _dumped;
    return AnimatedSwitcher(
      duration: KansoMotion.of(context, KansoMotion.medium),
      child: dumped == null ? _compose(context) : _done(context, dumped),
    );
  }

  Widget _compose(BuildContext context) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      key: const ValueKey('compose'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _title,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => unawaited(_dump()),
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Your idea',
            hintText: 'A title is enough for now',
          ),
        ),
        const SizedBox(height: KansoSpace.sm),
        TextField(
          controller: _note,
          minLines: 1,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'A line more (optional)',
          ),
        ),
        const SizedBox(height: KansoSpace.md),
        Text('Where was your head?', style: textTheme.titleSmall),
        Text(
          'Helps you remember it later',
          style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: KansoSpace.xs),
        Wrap(
          spacing: KansoSpace.xs,
          runSpacing: KansoSpace.xs,
          children: [
            for (final h in IdeaHeadspace.values.skip(1))
              ChoiceChip(
                avatar: Icon(
                  h.icon,
                  size: KansoIconSize.sm,
                  color: _headspace == h ? null : palette.resolveAccent(h.dye),
                ),
                label: Text(h.label),
                selected: _headspace == h,
                onSelected:
                    (_) => setState(
                      () =>
                          _headspace = _headspace == h ? IdeaHeadspace.none : h,
                    ),
              ),
          ],
        ),
        const SizedBox(height: KansoSpace.lg),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: palette.isInk ? palette.seal : null,
            minimumSize: const Size.fromHeight(KansoIconSize.minTapTarget),
          ),
          onPressed:
              _title.text.trim().isEmpty || _saving
                  ? null
                  : () => unawaited(_dump()),
          icon: const Icon(Icons.confirmation_number_outlined),
          label: const Text('Dump it · think later'),
        ),
      ],
    );
  }

  Widget _done(BuildContext context, IdeaCard card) {
    final palette = context.kanso;
    final textTheme = Theme.of(context).textTheme;
    final thinking = ref.watch(thinkingTimeProvider);
    final numbers =
        ref.watch(ideasControllerProvider).valueOrNull?.ticketNumbers ??
        const <String, int>{};
    final when =
        thinking.enabled
            ? 'It will wait for Thinking time on '
                '${_weekdays[thinking.weekday - 1]} '
                '${formatReminderMinute(thinking.minuteOfDay)}.'
            : 'It will wait on the platform until you have a quiet moment.';

    return Column(
      key: const ValueKey('done'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IdeaTicketTile(
          card: card,
          number: numbers[card.id] ?? 1,
          onTap: () {},
          onMore: () {},
        ),
        const SizedBox(height: KansoSpace.md),
        Row(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              color: palette.resolveAccent(KansoDyes.teaGreen),
            ),
            const SizedBox(width: KansoSpace.xs),
            Expanded(
              child: Text(
                'On the platform. Go back to your day.',
                style: textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: KansoSpace.xxs),
        Text(
          when,
          style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: KansoSpace.lg),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _again,
                child: const Text('Dump another'),
              ),
            ),
            const SizedBox(width: KansoSpace.sm),
            Expanded(
              child: FilledButton(
                onPressed: () {
                  final router = GoRouter.of(context);
                  Navigator.of(context).pop();
                  router.go(KansoRoutes.ideas);
                },
                child: const Text('See the platform'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
