import 'package:flutter_test/flutter_test.dart';
import 'package:kanso/core/reminders/kanso_reminders.dart';

void main() {
  test('reminderIdFor is stable, positive and never the Thinking time id', () {
    final a = reminderIdFor('habit-a');
    expect(reminderIdFor('habit-a'), a);
    expect(reminderIdFor('habit-b'), isNot(a));
    for (final key in ['', 'x', 'habit-a', '0f8c-uuid-like-1234']) {
      final id = reminderIdFor(key);
      expect(id, greaterThan(thinkingTimeReminderId));
      expect(id, lessThanOrEqualTo(0x7FFFFFFF));
    }
  });

  test('formatReminderMinute pads hours and minutes', () {
    expect(formatReminderMinute(0), '00:00');
    expect(formatReminderMinute(450), '07:30');
    expect(formatReminderMinute(21 * 60 + 5), '21:05');
  });

  test('Thinking time makes a weekly reminder only when it is on', () {
    expect(const ThinkingTimeSettings().toSpec(), isNull);
    final spec =
        const ThinkingTimeSettings(
          enabled: true,
          weekday: DateTime.saturday,
          minuteOfDay: 9 * 60,
        ).toSpec()!;
    expect(spec.id, thinkingTimeReminderId);
    expect(spec.weekdays, [DateTime.saturday]);
    expect(spec.minuteOfDay, 540);
    expect(spec.toMap()['skipDate'], isNull);
  });
}
