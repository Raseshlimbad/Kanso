import 'package:flutter/material.dart';

import '../../../../core/theme/kanso_colors.dart';
import '../../../habits/presentation/habit_icons.dart';
import '../../domain/idea_card.dart';

class IdeaFormResult {
  const IdeaFormResult({
    required this.title,
    required this.content,
    required this.colorHex,
    required this.tags,
    required this.isPinned,
    this.deleteRequested = false,
  });

  final String title;
  final String content;
  final String colorHex;
  final List<String> tags;
  final bool isPinned;
  final bool deleteRequested;
}

Future<IdeaFormResult?> showIdeaFormSheet(
  BuildContext context, {
  IdeaCard? initialCard,
  List<String> suggestedTags = const [],
}) {
  return showModalBottomSheet<IdeaFormResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: KansoColors.bgCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder:
        (context) => _IdeaFormSheet(
          initialCard: initialCard,
          suggestedTags: suggestedTags,
        ),
  );
}

class _IdeaFormSheet extends StatefulWidget {
  const _IdeaFormSheet({this.initialCard, required this.suggestedTags});

  final IdeaCard? initialCard;
  final List<String> suggestedTags;

  @override
  State<_IdeaFormSheet> createState() => _IdeaFormSheetState();
}

class _IdeaFormSheetState extends State<_IdeaFormSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _tagInputController;

  late String _colorHex;
  late bool _isPinned;
  late List<String> _tags;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final c = widget.initialCard;
    _titleController = TextEditingController(text: c?.title ?? '');
    _contentController = TextEditingController(text: c?.content ?? '');
    _tagInputController = TextEditingController();
    _colorHex = c?.colorHex ?? '#F6C6A5';
    _isPinned = c?.isPinned ?? false;
    _tags = List<String>.from(c?.tags ?? const <String>[]);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagInputController.dispose();
    super.dispose();
  }

  void _addTagFromInput() {
    final raw = _tagInputController.text.trim();
    if (raw.isEmpty) return;

    final pieces = raw
        .split(',')
        .map((s) => s.trim().replaceFirst(RegExp(r'^#+'), ''))
        .where((s) => s.isNotEmpty);

    setState(() {
      for (final piece in pieces) {
        final exists = _tags.any((t) => t.toLowerCase() == piece.toLowerCase());
        if (!exists) _tags.add(piece);
      }
      _tagInputController.clear();
    });
  }

  void _toggleSuggestedTag(String tag) {
    setState(() {
      final idx = _tags.indexWhere((t) => t.toLowerCase() == tag.toLowerCase());
      if (idx >= 0) {
        _tags.removeAt(idx);
      } else {
        _tags.add(tag);
      }
    });
  }

  void _submit() {
    // Include any tag currently typed in the tag field before saving.
    if (_tagInputController.text.trim().isNotEmpty) {
      _addTagFromInput();
    }

    final rawTitle = _titleController.text.trim();
    final rawContent = _contentController.text.trim();

    if (rawTitle.isEmpty && rawContent.isEmpty) {
      setState(() => _validationError = 'Write a quick title or thought first');
      return;
    }

    // Allow frictionless single-field capture: if title is empty, derive a clean short title from content.
    final resolvedTitle =
        rawTitle.isNotEmpty
            ? rawTitle
            : (rawContent.split('\n').first.length > 42
                ? '${rawContent.split('\n').first.substring(0, 42).trim()}…'
                : rawContent.split('\n').first);

    Navigator.of(context).pop(
      IdeaFormResult(
        title: resolvedTitle,
        content: rawContent,
        colorHex: _colorHex,
        tags: _tags,
        isPinned: _isPinned,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEditing = widget.initialCard != null;
    final accent = parseHexColor(_colorHex, fallback: KansoColors.warmPeach);

    final quickSuggestions =
        widget.suggestedTags
            .where((t) => !_tags.any((e) => e.toLowerCase() == t.toLowerCase()))
            .take(8)
            .toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: KansoColors.borderHairline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    isEditing ? 'Edit Idea' : 'Quick Idea',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(fontSize: 21),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: _isPinned ? 'Unpin idea' : 'Pin idea',
                    onPressed: () => setState(() => _isPinned = !_isPinned),
                    icon: Icon(
                      _isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      color: _isPinned ? accent : KansoColors.textSecondary,
                    ),
                  ),
                  if (isEditing)
                    IconButton(
                      tooltip: 'Delete idea',
                      onPressed: () {
                        Navigator.of(context).pop(
                          IdeaFormResult(
                            title: _titleController.text.trim(),
                            content: _contentController.text.trim(),
                            colorHex: _colorHex,
                            tags: _tags,
                            isPinned: _isPinned,
                            deleteRequested: true,
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: KansoColors.blushRose,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _titleController,
                autofocus: !isEditing,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                onChanged: (_) {
                  if (_validationError != null) {
                    setState(() => _validationError = null);
                  }
                },
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
                decoration: const InputDecoration(
                  hintText: 'Title (optional)',
                  filled: true,
                  fillColor: KansoColors.bgSubtle,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _contentController,
                maxLines: 5,
                minLines: 3,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) {
                  if (_validationError != null) {
                    setState(() => _validationError = null);
                  }
                },
                decoration: const InputDecoration(
                  hintText: 'Dump your thought here…',
                  filled: true,
                  fillColor: KansoColors.bgSubtle,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (_validationError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _validationError!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: KansoColors.blushRose,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tagInputController,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addTagFromInput(),
                      decoration: const InputDecoration(
                        hintText: 'Add tag (e.g. app, reading, life)',
                        prefixIcon: Icon(Icons.tag_rounded, size: 18),
                        isDense: true,
                        filled: true,
                        fillColor: KansoColors.bgSubtle,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Add tag',
                    onPressed: _addTagFromInput,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              if (_tags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final tag in _tags)
                      InputChip(
                        label: Text('#$tag'),
                        backgroundColor: accent.withValues(alpha: 0.18),
                        side: BorderSide(color: accent.withValues(alpha: 0.6)),
                        onDeleted: () {
                          setState(() => _tags.remove(tag));
                        },
                      ),
                  ],
                ),
              ],
              if (quickSuggestions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final tag in quickSuggestions)
                      ActionChip(
                        label: Text('+$tag'),
                        backgroundColor: KansoColors.bgSubtle,
                        onPressed: () => _toggleSuggestedTag(tag),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  for (final hex in habitPastelHexOptions)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () => setState(() => _colorHex = hex),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: parseHexColor(hex),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  _colorHex == hex
                                      ? KansoColors.textPrimary
                                      : Colors.transparent,
                              width: 2.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: KansoColors.bgCanvas,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _submit,
                  child: Text(
                    isEditing ? 'Save Changes' : 'Save Idea',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
