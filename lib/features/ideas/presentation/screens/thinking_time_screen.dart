import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/feel/kanso_feel.dart';
import '../../../../core/theme/kanso_colors.dart';
import '../../../../core/theme/kanso_tokens.dart';
import '../../../../core/ui/kanso_ui.dart';
import '../../../habits/presentation/controllers/habits_controller.dart';
import '../../../habits/presentation/widgets/habit_form_sheet.dart';
import '../../../journal/presentation/controllers/journal_controller.dart';
import '../../domain/idea_card.dart';
import '../../domain/idea_platform.dart';
import '../controllers/ideas_controller.dart';
import '../widgets/idea_actions.dart';
import '../widgets/idea_links_section.dart';
import '../widgets/idea_stage_rail.dart';
import '../widgets/idea_ticket_tile.dart';
import '../widgets/thinking_prompt_field.dart';

/// Thinking time: one ticket at a time. Answer a few questions, punch it
/// forward, connect it, then turn it into a ritual, journal it or let go.
class ThinkingTimeScreen extends ConsumerStatefulWidget {
  const ThinkingTimeScreen({super.key, this.startIdeaId});

  /// Open on this idea first (from a tapped ticket).
  final String? startIdeaId;

  @override
  ConsumerState<ThinkingTimeScreen> createState() => _ThinkingTimeScreenState();
}

class _ThinkingTimeScreenState extends ConsumerState<ThinkingTimeScreen> {
  final _why = TextEditingController();
  final _next = TextEditingController();
  final _stop = TextEditingController();

  /// Ticket ids in the order this session walks them. Fixed when the
  /// screen opens so punching a ticket does not reshuffle the queue.
  List<String>? _queue;
  int _index = 0;
  String? _loadedId;

  @override
  void dispose() {
    _why.dispose();
    _next.dispose();
    _stop.dispose();
    super.dispose();
  }

  void _ensureQueue(List<IdeaCard> all) {
    if (_queue != null) return;
    final ids = thinkingTimeQueue(all).map((i) => i.id).toList();
    final start = widget.startIdeaId;
    if (start != null && all.any((i) => i.id == start)) {
      ids
        ..remove(start)
        ..insert(0, start);
    }
    _queue = ids;
  }

  void _loadFields(IdeaCard card) {
    if (_loadedId == card.id) return;
    _loadedId = card.id;
    _why.text = card.whyItMatters;
    _next.text = card.nextStep;
    _stop.text = card.whatCouldStop;
  }

  Future<void> _saveAnswers(IdeaCard card) async {
    if (_why.text == card.whyItMatters &&
        _next.text == card.nextStep &&
        _stop.text == card.whatCouldStop) {
      return;
    }
    await ref
        .read(ideasControllerProvider.notifier)
        .saveThinking(
          card,
          whyItMatters: _why.text.trim(),
          nextStep: _next.text.trim(),
          whatCouldStop: _stop.text.trim(),
        );
  }

  Future<void> _go(IdeaCard current, int delta) async {
    FocusScope.of(context).unfocus();
    await _saveAnswers(current);
    if (!mounted) return;
    final length = _queue?.length ?? 0;
    if (length == 0) return;
    unawaited(ref.read(kansoFeelProvider.notifier).play(KansoSound.paper));
    setState(() => _index = (_index + delta) % length);
  }

  void _jumpTo(IdeaCard card) {
    final queue = _queue!;
    if (!queue.contains(card.id)) queue.insert(_index + 1, card.id);
    setState(() => _index = queue.indexOf(card.id));
  }

  Future<void> _punch(IdeaCard card) async {
    await _saveAnswers(card);
    unawaited(ref.read(kansoFeelProvider.notifier).play(KansoSound.stamp));
    final latest = ref.read(ideasControllerProvider).valueOrNull?.byId(card.id);
    await ref
        .read(ideasControllerProvider.notifier)
        .punchForward(latest ?? card);
  }

  Future<void> _makeRitual(IdeaCard card) async {
    await _saveAnswers(card);
    if (!mounted) return;
    final why =
        card.whyItMatters.trim().isNotEmpty
            ? card.whyItMatters.trim()
            : _why.text.trim();
    final result = await showHabitFormSheet(
      context,
      draftName: card.title,
      draftWhy: why.isEmpty ? card.content : why,
    );
    if (result == null || !mounted) return;
    await ref
        .read(habitsControllerProvider.notifier)
        .createHabit(
          name: result.name,
          description: result.description,
          iconName: result.iconName,
          colorHex: result.colorHex,
          parameterType: result.parameterType,
          targetValue: result.targetValue,
          unit: result.unit,
          category: result.category,
          timeOfDay: result.timeOfDay,
          restDaysPerMonth: result.restDaysPerMonth,
          reminderMinute: result.reminderMinute,
        );
    final latest = ref.read(ideasControllerProvider).valueOrNull?.byId(card.id);
    await ref
        .read(ideasControllerProvider.notifier)
        .setStage(
          latest ?? card,
          IdeaStage.bloom,
          outcome: 'Ritual: ${result.name}',
        );
    unawaited(ref.read(kansoFeelProvider.notifier).play(KansoSound.bell));
    _snack('"${result.name}" is now a ritual on Today.');
  }

  Future<void> _journal(IdeaCard card, int number) async {
    await _saveAnswers(card);
    final latest = ref.read(ideasControllerProvider).valueOrNull?.byId(card.id);
    await ref
        .read(ideasControllerProvider.notifier)
        .journalIdea(latest ?? card, number: number);
    ref.invalidate(journalControllerProvider);
    unawaited(ref.read(kansoFeelProvider.notifier).play(KansoSound.stamp));
    _snack('Added to today\'s journal.');
  }

  Future<void> _letGo(IdeaCard card) async {
    await _saveAnswers(card);
    final latest =
        ref.read(ideasControllerProvider).valueOrNull?.byId(card.id) ?? card;
    final ctrl = ref.read(ideasControllerProvider.notifier);
    await ctrl.setStage(latest, IdeaStage.letGo, outcome: 'Let go');
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Let go of "${card.title}".'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed:
                () => unawaited(
                  ctrl.setStage(latest, latest.stage, outcome: latest.outcome),
                ),
          ),
        ),
      );
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(ideasControllerProvider);
    final view = asyncState.valueOrNull;
    if (view != null) _ensureQueue(view.allIdeas);
    final queue = _queue ?? const <String>[];
    final current =
        view == null || queue.isEmpty
            ? null
            : view.byId(queue[_index.clamp(0, queue.length - 1)]);
    if (current != null) _loadFields(current);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thinking time'),
        actions: [
          if (current != null && queue.length > 1) ...[
            IconButton(
              tooltip: 'Previous ticket',
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: () => unawaited(_go(current, -1)),
            ),
            Center(child: Text('${_index + 1} of ${queue.length}')),
            IconButton(
              tooltip: 'Next ticket',
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: () => unawaited(_go(current, 1)),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child:
            view == null
                ? const Center(child: CircularProgressIndicator())
                : current == null
                ? const KansoEmptyState(
                  icon: Icons.self_improvement_rounded,
                  title: 'All caught up',
                  message:
                      'No seeds or sprouts are waiting. Dump an idea whenever '
                      'one comes and it will be here next time.',
                )
                : _body(context, view, current),
      ),
    );
  }

  Widget _body(BuildContext context, IdeasViewState view, IdeaCard card) {
    final palette = context.kanso;
    final number = view.ticketNumbers[card.id] ?? 0;
    final open = card.stage != IdeaStage.letGo;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            KansoSpace.md,
            KansoSpace.xs,
            KansoSpace.md,
            // Room for the floating dock.
            KansoSpace.xxl * 2.5,
          ),
          children: [
            IdeaTicketTile(
              card: card,
              number: number,
              onTap:
                  () => unawaited(
                    openEditIdeaSheet(context, ref, card, view.allTags),
                  ),
              onMore: () => unawaited(showIdeaQuickActions(context, ref, card)),
            ),
            const SizedBox(height: KansoSpace.lg),
            IdeaStageRail(
              stage: card.stage,
              onPunch: () => unawaited(_punch(card)),
            ),
            const SizedBox(height: KansoSpace.lg),
            ThinkingPromptField(
              question: 'Why does it matter?',
              hint: 'Tap to think about it…',
              controller: _why,
              onSave: () => unawaited(_saveAnswers(card)),
            ),
            const SizedBox(height: KansoSpace.md),
            ThinkingPromptField(
              question: 'Smallest next step',
              hint: 'One thing you could do this week',
              controller: _next,
              onSave: () => unawaited(_saveAnswers(card)),
            ),
            const SizedBox(height: KansoSpace.md),
            ThinkingPromptField(
              question: 'What could stop it?',
              hint: 'And how you would get past it',
              controller: _stop,
              onSave: () => unawaited(_saveAnswers(card)),
            ),
            const SizedBox(height: KansoSpace.md),
            IdeaLinksSection(
              idea: card,
              allIdeas: view.allIdeas,
              numbers: view.ticketNumbers,
              onOpen: _jumpTo,
              onChanged:
                  (ids) => unawaited(
                    ref
                        .read(ideasControllerProvider.notifier)
                        .saveThinking(card, linkedIdeaIds: ids),
                  ),
            ),
            const SizedBox(height: KansoSpace.lg),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: palette.isInk ? palette.seal : null,
                minimumSize: const Size.fromHeight(KansoIconSize.minTapTarget),
              ),
              onPressed: open ? () => unawaited(_makeRitual(card)) : null,
              icon: const Icon(Icons.repeat_rounded),
              label: const Text('Make it a ritual'),
            ),
            const SizedBox(height: KansoSpace.xs),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        open ? () => unawaited(_journal(card, number)) : null,
                    icon: const Icon(Icons.menu_book_outlined),
                    label: const Text('Journal it'),
                  ),
                ),
                const SizedBox(width: KansoSpace.xs),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: open ? () => unawaited(_letGo(card)) : null,
                    icon: const Icon(Icons.air_rounded),
                    label: const Text('Let go'),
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
