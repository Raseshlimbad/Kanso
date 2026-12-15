import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/kanso_database.dart';
import '../../../core/utils/date_key.dart';
import '../domain/idea_card.dart';

class IdeaRepository {
  IdeaRepository(this._database, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final KansoDatabase _database;
  final Uuid _uuid;

  Database get _db => _database.raw;

  Future<List<IdeaCard>> getIdeas({String? searchQuery, String? tag}) async {
    final rows = await _db.query(
      'idea_cards',
      orderBy: 'is_pinned DESC, updated_at DESC',
    );

    var cards = rows.map(IdeaCard.fromMap).toList();

    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      cards =
          cards.where((card) {
            return card.title.toLowerCase().contains(q) ||
                card.content.toLowerCase().contains(q) ||
                card.tags.any((t) => t.toLowerCase().contains(q));
          }).toList();
    }

    if (tag != null && tag.trim().isNotEmpty) {
      final normalized = tag.trim().toLowerCase();
      cards =
          cards
              .where((c) => c.tags.any((t) => t.toLowerCase() == normalized))
              .toList();
    }

    return cards;
  }

  Future<List<IdeaCard>> getIdeasByDate(String dateKey) async {
    final rows = await _db.query(
      'idea_cards',
      where: 'created_date = ?',
      whereArgs: [dateKey],
      orderBy: 'created_at ASC',
    );
    return rows.map(IdeaCard.fromMap).toList();
  }

  Future<List<IdeaCard>> getIdeasInRange(
    String startDate,
    String endDate,
  ) async {
    final rows = await _db.query(
      'idea_cards',
      where: 'created_date >= ? AND created_date <= ?',
      whereArgs: [startDate, endDate],
      orderBy: 'created_at ASC',
    );
    return rows.map(IdeaCard.fromMap).toList();
  }

  Future<IdeaCard> createIdea({
    required String title,
    String content = '',
    String colorHex = '#F6C6A5',
    List<String> tags = const [],
    bool isPinned = false,
    IdeaHeadspace headspace = IdeaHeadspace.none,
    String? createdDate,
  }) async {
    final now = DateTime.now().toUtc();
    final card = IdeaCard(
      id: _uuid.v4(),
      title: title.trim(),
      content: content.trim(),
      colorHex: colorHex,
      tags: tags.map((t) => t.trim()).where((t) => t.isNotEmpty).toList(),
      isPinned: isPinned,
      headspace: headspace,
      createdDate: createdDate ?? DateKey.fromDate(now.toLocal()),
      createdAt: now,
      updatedAt: now,
    );

    await _db.insert('idea_cards', card.toMap());
    return card;
  }

  Future<IdeaCard> updateIdea(IdeaCard card) async {
    final updated = card.copyWith(updatedAt: DateTime.now().toUtc());
    await _db.update(
      'idea_cards',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [updated.id],
    );
    return updated;
  }

  Future<void> togglePin(String id, {required bool isPinned}) async {
    await _db.update(
      'idea_cards',
      {
        'is_pinned': isPinned ? 1 : 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Puts a deleted card back exactly as it was (Undo).
  Future<void> insertIdea(IdeaCard card) async {
    await _db.insert(
      'idea_cards',
      card.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteIdea(String id) async {
    await _db.delete('idea_cards', where: 'id = ?', whereArgs: [id]);
  }
}
