import 'dart:convert';

/// Where an idea is on its way: a ticket moves Seed → Sprout → Bloom, or
/// is let go.
enum IdeaStage {
  seed('Seed', 'Waiting'),
  sprout('Sprout', 'Growing'),
  bloom('Bloom', 'Bloomed'),
  letGo('Let go', 'Let go');

  const IdeaStage(this.label, this.platformLabel);

  final String label;

  /// Name of this stage's tab on the ideas platform.
  final String platformLabel;

  /// The next stage when a ticket is punched forward, or null at the end.
  IdeaStage? get next => switch (this) {
    IdeaStage.seed => IdeaStage.sprout,
    IdeaStage.sprout => IdeaStage.bloom,
    IdeaStage.bloom || IdeaStage.letGo => null,
  };

  static IdeaStage fromName(String? raw) {
    return IdeaStage.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => IdeaStage.seed,
    );
  }
}

/// "Where was your head?" when the idea came. Helps you remember it later.
enum IdeaHeadspace {
  none(''),
  walk('a walk'),
  work('work'),
  commute('the commute'),
  shower('the shower'),
  bed('bed');

  const IdeaHeadspace(this.phrase);

  /// Short phrase for "FROM …" on a ticket.
  final String phrase;

  String get label => switch (this) {
    IdeaHeadspace.none => 'Somewhere',
    IdeaHeadspace.walk => 'Walk',
    IdeaHeadspace.work => 'Work',
    IdeaHeadspace.commute => 'Commute',
    IdeaHeadspace.shower => 'Shower',
    IdeaHeadspace.bed => 'Bed',
  };

  static IdeaHeadspace fromName(String? raw) {
    return IdeaHeadspace.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => IdeaHeadspace.none,
    );
  }
}

class IdeaCard {
  const IdeaCard({
    required this.id,
    required this.title,
    this.content = '',
    this.colorHex = '#F6C6A5',
    this.tags = const [],
    this.isPinned = false,
    this.stage = IdeaStage.seed,
    this.headspace = IdeaHeadspace.none,
    this.whyItMatters = '',
    this.nextStep = '',
    this.whatCouldStop = '',
    this.linkedIdeaIds = const [],
    this.outcome = '',
    required this.createdDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String content;
  final String colorHex;
  final List<String> tags;
  final bool isPinned;
  final IdeaStage stage;
  final IdeaHeadspace headspace;

  /// Thinking time answers.
  final String whyItMatters;
  final String nextStep;
  final String whatCouldStop;

  /// Ideas this one connects to.
  final List<String> linkedIdeaIds;

  /// Where the ticket went, e.g. "Became a ritual: Walk". Empty while open.
  final String outcome;

  /// Canonical YYYY-MM-DD creation date used to auto-link ideas into daily journals.
  final String createdDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  IdeaCard copyWith({
    String? title,
    String? content,
    String? colorHex,
    List<String>? tags,
    bool? isPinned,
    IdeaStage? stage,
    IdeaHeadspace? headspace,
    String? whyItMatters,
    String? nextStep,
    String? whatCouldStop,
    List<String>? linkedIdeaIds,
    String? outcome,
    DateTime? updatedAt,
  }) {
    return IdeaCard(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      colorHex: colorHex ?? this.colorHex,
      tags: tags ?? this.tags,
      isPinned: isPinned ?? this.isPinned,
      stage: stage ?? this.stage,
      headspace: headspace ?? this.headspace,
      whyItMatters: whyItMatters ?? this.whyItMatters,
      nextStep: nextStep ?? this.nextStep,
      whatCouldStop: whatCouldStop ?? this.whatCouldStop,
      linkedIdeaIds: linkedIdeaIds ?? this.linkedIdeaIds,
      outcome: outcome ?? this.outcome,
      createdDate: createdDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'color_hex': colorHex,
      'tags_json': jsonEncode(tags),
      'is_pinned': isPinned ? 1 : 0,
      'stage': stage.name,
      'headspace': headspace == IdeaHeadspace.none ? '' : headspace.name,
      'prompt_why': whyItMatters,
      'prompt_next': nextStep,
      'prompt_stop': whatCouldStop,
      'links_json': jsonEncode(linkedIdeaIds),
      'outcome': outcome,
      'created_date': createdDate,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory IdeaCard.fromMap(Map<String, Object?> map) {
    final decoded = jsonDecode(map['tags_json'] as String? ?? '[]');
    final parsedTags =
        decoded is List
            ? decoded.map((e) => e.toString()).toList()
            : const <String>[];
    final decodedLinks = jsonDecode(map['links_json'] as String? ?? '[]');
    final links =
        decodedLinks is List
            ? decodedLinks.map((e) => e.toString()).toList()
            : const <String>[];

    return IdeaCard(
      id: map['id']! as String,
      title: map['title']! as String,
      content: map['content'] as String? ?? '',
      colorHex: map['color_hex'] as String? ?? '#F6C6A5',
      tags: parsedTags,
      isPinned: (map['is_pinned'] as int? ?? 0) == 1,
      stage: IdeaStage.fromName(map['stage'] as String?),
      headspace: IdeaHeadspace.fromName(map['headspace'] as String?),
      whyItMatters: map['prompt_why'] as String? ?? '',
      nextStep: map['prompt_next'] as String? ?? '',
      whatCouldStop: map['prompt_stop'] as String? ?? '',
      linkedIdeaIds: links,
      outcome: map['outcome'] as String? ?? '',
      createdDate: map['created_date']! as String,
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }
}
