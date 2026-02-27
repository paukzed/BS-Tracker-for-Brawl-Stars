String fmtNum(dynamic n) {
  if (n == null) return '0';
  final s = n.toString();
  if (s.length <= 3) return s;
  final buf = StringBuffer();
  int c = 0;
  for (int i = s.length - 1; i >= 0; i--) {
    if (c > 0 && c % 3 == 0) buf.write(' ');
    buf.write(s[i]);
    c++;
  }
  return buf.toString().split('').reversed.join();
}

String cleanDesc(String raw) {
  var s = raw;
  s = s.replaceAll(RegExp(r'<\/?[a-zA-Z][^>]*>'), '');
  s = s
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&amp;', '&');
  s = s.replaceAll('\\n', '\n');
  return s.trim();
}

const Map<String, String> _modeNames = {
  'gemGrab': 'Захват кристаллов',
  'brawlBall': 'Бравл-бол',
  'heist': 'Ограбление',
  'bounty': 'Награда',
  'siege': 'Осада',
  'soloShowdown': 'Соло',
  'duoShowdown': 'Дуо',
  'hotZone': 'Горячая зона',
  'knockout': 'Нокаут',
  'wipeout': 'Зачистка',
  'duels': 'Дуэли',
  'paintBrawl': 'Покраска',
  'trophyThieves': 'Воры трофеев',
  'basketBrawl': 'Баскет-бравл',
  'volleyBrawl': 'Волей-бравл',
  'payload': 'Payload',
  'roboRumble': 'Робо-рамбл',
  'bossFight': 'Бой с боссом',
  'bigGame': 'Большая охота',
  'lastStand': 'Последний рубеж',
  'superCityRampage': 'Рэмпейдж',
};

String modeName(String mode) => _modeNames[mode] ?? mode;

