import 'package:flutter_test/flutter_test.dart';
import 'package:snake_catcher/clips.dart';
import 'package:snake_catcher/telegram_bot.dart';

void main() {
  test('strict clip identifiers prevent path traversal', () {
    expect(Clips.validId('20261229_021500'), true);
    expect(Clips.validId('../../private'), false);
    expect(Clips.validId('20261229_021500/../other'), false);
  });
  test('Telegram disabled by default and private recipients only', () {
    final bot = TelegramBot();
    expect(bot.ready, false);
    bot.ownerChatId = '-123';
    bot.subscribers = [const Subscriber('123', 'Example'), const Subscriber('-1000', 'Group')];
    expect(bot.recipients, {'123'});
    expect(TelegramBot.validJoinCode('short'), false);
    expect(TelegramBot.validJoinCode('long-demo-code'), true);
    bot.resetSubscribers();
    expect(bot.recipients, isEmpty);
  });
}
