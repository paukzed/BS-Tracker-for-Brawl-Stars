/// Meta tips for maps.
/// Key = map ID (int from Brawlapi/Brawlify).
/// Fill in picks, bans, and notes — leave lists empty to show nothing.
/// Data source: brawlace.com/meta + brawltime.ninja (Feb 2026)
library map_meta_tips;

class MapTips {
  /// Brawlers to pick on this map (names as displayed in game, uppercase).
  final List<String> picks;

  /// Brawlers to ban on this map.
  final List<String> bans;

  /// Short meta note about the map (playstyle, tips, etc.).
  final String note;

  const MapTips({
    this.picks = const [],
    this.bans = const [],
    this.note = '',
  });
}

const Map<int, MapTips> kMapMetaTips = {

  // ─── GEM GRAB ────────────────────────────────────────────────────────────────

  // Hard Rock Mine
  15000007: MapTips(
    picks: ['Glowbert', 'Pierce', 'Brock', 'Poco', 'Emz'],
    bans:  ['Leon', 'Edgar', 'Mortis'],
    note:  'Тесная карта с центральным тоннелем. Glowbert и Pierce доминируют в текущей мете. Держи центр — кристаллы твои.',
  ),
  // Crystal Arcade
  15000008: MapTips(
    picks: ['Colt', 'Edgar', 'Emz', 'Glowbert', 'Pierce'],
    bans:  ['Mortis', 'Leon', 'Bull'],
    note:  'Длинные коридоры дают преимущество снайперам и рикошетным бравлерам. Colt здесь особенно силён.',
  ),
  // Undermine
  15000011: MapTips(
    picks: ['Colt', 'Brock', 'Edgar', 'Glowbert', 'Emz'],
    bans:  ['El Primo', 'Bull', 'Rosa'],
    note:  'Много укрытий, длинные линии. Дальнобойные бравлеры контролируют карту. Мобильных ближников банить.',
  ),
  // Gem Fort
  15000256: MapTips(
    picks: ['Poco', 'Byron', 'Glowbert', 'Pierce', 'Pam'],
    bans:  ['Mortis', 'Edgar', 'Leon'],
    note:  'Открытая карта. Нужен хиллер и бравлер с контролем. Glowbert отлично держит центр под AoE.',
  ),
  // Double Swoosh
  15000115: MapTips(
    picks: ['Sandy', 'Gene', 'Tara', 'Glowbert', 'Pierce'],
    bans:  ['Mortis', 'Leon', 'Edgar'],
    note:  'Широкая карта с двумя проходами. Зонеры с AoE-атаками контролируют центр, не давая вражеской команде держать кристаллы.',
  ),
  // Rustic Arcade
  15000343: MapTips(
    picks: ['Glowbert', 'Colt', 'Emz', 'Brock', 'Pierce'],
    bans:  ['El Primo', 'Bull', 'Mortis'],
    note:  'Полуоткрытая карта. Дальнобойные бравлеры в приоритете. Избегай открытых зон с ближниками.',
  ),

  // ─── BRAWL BALL ──────────────────────────────────────────────────────────────

  // Backyard Bowl
  15000024: MapTips(
    picks: ['Glowbert', 'Trunk', 'Mortis', 'Rico', 'Gigi'],
    bans:  ['Piper', 'Brock', 'Belle'],
    note:  'Главная мета-карта для Glowbert и Mortis. Комбо Mortis+Rico+Bibi стабильно выигрывает. Пробивай стены суперами.',
  ),
  // Triple Dribble
  15000025: MapTips(
    picks: ['Mortis', 'Rico', 'Glowbert', 'Gigi', 'Finx'],
    bans:  ['Brock', 'Piper', 'Belle'],
    note:  'Три пути к воротам. Rico рикошетит по тоннелям, Mortis врывается. Finx мощен на закрытых коридорах.',
  ),
  // Pinhole Punt
  15000026: MapTips(
    picks: ['Glowbert', 'Trunk', 'Ziggy', 'Pierce', 'Gigi'],
    bans:  ['Brock', 'Piper', 'Colt'],
    note:  'Средний размер карты. Trunk и Ziggy хорошо держат мяч. Glowbert доминирует в текущей мете — баньте его в первую очередь.',
  ),
  // Sneaky Fields
  15000050: MapTips(
    picks: ['Mortis', 'Rico', 'Bibi', 'Glowbert', 'Colt'],
    bans:  ['Piper', 'Belle', 'Brock'],
    note:  'Много кустов — Mortis особенно опасен. Rico бьёт от стен. Команда Bibi+Mortis+Rico имеет лучший процент побед.',
  ),
  // Pinball Dreams
  15000118: MapTips(
    picks: ['Rico', 'Colt', 'Glowbert', 'Mortis', 'Bibi'],
    bans:  ['Piper', 'Brock', 'Belle'],
    note:  'Много стен для рикошета. Rico здесь лучший пикер — атаки отлетают по всей карте. Colt тоже отлично работает.',
  ),
  // Super Beach
  15000051: MapTips(
    picks: ['Glowbert', 'Trunk', 'Gigi', 'Ziggy', 'Pierce'],
    bans:  ['El Primo', 'Bull', 'Rosa'],
    note:  'Открытая пляжная карта. Бравлеры с дальнобойностью диктуют темп игры. Используй скорость для быстрых голов.',
  ),

  // ─── HEIST ────────────────────────────────────────────────────────────────────

  // Hot Potato
  15000053: MapTips(
    picks: ['Chuck', 'Colt', 'Brock', 'Glowbert', 'Gigi'],
    bans:  ['Frank', 'Rosa', 'Jacky'],
    note:  'Chuck здесь ТОП — 60.6% WR. Настраивай рельсы к сейфу и взрывай через стены. Gigi тоже отлично работает.',
  ),
  // Safe Zone
  15000019: MapTips(
    picks: ['Chuck', 'Colt', 'Rico', 'Glowbert', 'Gigi'],
    bans:  ['Bull', 'El Primo', 'Rosa'],
    note:  'Открытые коридоры — снайперы и высокий DPS сносят сейф быстро. Chuck незаменим если правильно разместить рельсы.',
  ),
  // Bridge Too Far
  15000072: MapTips(
    picks: ['Colt', 'Chuck', 'Bibi', 'Nita', 'Glowbert'],
    bans:  ['Rosa', 'Frank', 'El Primo'],
    note:  'Длинный мост ограничивает движение. Colt + Chuck лучший дуэт для этой карты. Контролируй мост и атакуй сейф издалека.',
  ),

  // ─── BOUNTY ───────────────────────────────────────────────────────────────────

  // Shooting Star
  15000005: MapTips(
    picks: ['Glowbert', 'Pierce', 'Piper', 'Byron', 'Mandy'],
    bans:  ['El Primo', 'Bull', 'Rosa'],
    note:  'Максимально открытая. Glowbert и Pierce — топ мета. Снайперы в своей стихии. Ближники почти бесполезны.',
  ),
  // Hideout
  15000022: MapTips(
    picks: ['Glowbert', 'Trunk', 'Pierce', 'Piper', 'Byron'],
    bans:  ['Mortis', 'Leon', 'Edgar'],
    note:  'Много кустов для засад. Держи кусты под контролем. Sniper-комбо Byron+Piper+Mandy имеет лучший процент побед.',
  ),
  // Layer Cake
  15000082: MapTips(
    picks: ['Glowbert', 'Pierce', 'Grom', 'Piper', 'Byron'],
    bans:  ['Mortis', 'Edgar', 'Bull'],
    note:  'Многоуровневая карта. Снайперы с верхней позиции доминируют. Grom отлично бьёт навесом через укрытия.',
  ),
  // Dry Season
  15000083: MapTips(
    picks: ['Glowbert', 'Trunk', 'Ziggy', 'Piper', 'Byron'],
    bans:  ['Mortis', 'Leon', 'Edgar'],
    note:  'Длинные линии огня. Стелс-ближники опасны для снайперов — баньте первыми. Ziggy мощен благодаря своей дальности.',
  ),
  // No Excuses
  15000295: MapTips(
    picks: ['Pierce', 'Glowbert', 'Piper', 'Mandy', 'Byron'],
    bans:  ['El Primo', 'Bull', 'Rosa'],
    note:  'Открытая карта с минимумом укрытий. Дальнобойные бравлеры полностью контролируют игру.',
  ),

  // ─── KNOCKOUT ─────────────────────────────────────────────────────────────────

  // Goldarm Gulch
  15000367: MapTips(
    picks: ['Glowbert', 'Trunk', 'Ziggy', 'Pierce', 'Finx'],
    bans:  ['Leon', 'Mortis', 'Edgar'],
    note:  'Много укрытий. Glowbert (75.7% WR) и Pierce (74.9% WR) — топ мета. Finx оправдывает 68.6% WR именно в этом режиме.',
  ),
  // Flaring Phoenix
  15000440: MapTips(
    picks: ['Glowbert', 'Pierce', 'Ziggy', 'Brock', 'Mandy'],
    bans:  ['El Primo', 'Rosa', 'Bull'],
    note:  'Открытый центр. Команда Sirius+Brock+Mandy/Piper имеет лучший winrate. Дальнобойные бравлеры контролируют центр.',
  ),
  // Belle Rock
  15000368: MapTips(
    picks: ['Glowbert', 'Sirius', 'Trunk', 'Pierce', 'Mandy'],
    bans:  ['El Primo', 'Bull', 'Jacky'],
    note:  'Снайперская карта. Piper, Mandy, Byron — идеальный трио. Танки легко убиваются на открытых участках.',
  ),
  // Deep End
  15000429: MapTips(
    picks: ['Glowbert', 'Gigi', 'Pierce', 'Ash', 'Trunk'],
    bans:  ['Piper', 'Brock', 'Belle'],
    note:  'Полузакрытая карта. Хорошо работают бравлеры с AoE. Gigi отличается 63.2% WR здесь.',
  ),
  // Healthy Middle Ground
  15000581: MapTips(
    picks: ['Glowbert', 'Pierce', 'Colt', 'Emz', 'Trunk'],
    bans:  ['Mortis', 'Leon', 'Edgar'],
    note:  'Сбалансированная карта. Подходят разные архетипы. Контроль центра критически важен для победы.',
  ),

  // ─── HOT ZONE ─────────────────────────────────────────────────────────────────

  // Open Business
  15000292: MapTips(
    picks: ['Glowbert', 'Trunk', 'Doug', 'Ziggy', 'Bibi'],
    bans:  ['Piper', 'Brock', 'Belle'],
    note:  'Стоять в зоне под снайперским огнём сложно. Glowbert (71.5% WR) и Doug (67.2% WR) — топ мета. AoE-зонеры обязательны.',
  ),
  // Dueling Beetles
  15000306: MapTips(
    picks: ['Glowbert', 'Trunk', 'Sam', 'Ziggy', 'Gigi'],
    bans:  ['Piper', 'Brock', 'Mandy'],
    note:  'Несколько зон требуют широкого покрытия. Комбо Emz+Spike+Kit лучшее по статистике. Нужны бравлеры с AoE.',
  ),
  // Ring Of Fire
  15000300: MapTips(
    picks: ['Glowbert', 'Trunk', 'Doug', 'Bibi', 'Ash'],
    bans:  ['Piper', 'Belle', 'Brock'],
    note:  'Центральная зона в огненном кольце. Выживаемость в зоне критична. Выбирай бравлеров с высоким HP и самолечением.',
  ),

  // ─── SOLO SHOWDOWN ────────────────────────────────────────────────────────────

  // Skull Creek
  15000013: MapTips(
    picks: ['Glowbert', 'Trunk', 'Pierce', 'Gigi', 'Sirius'],
    bans:  [],
    note:  'Много кустов. Glowbert (70.9% WR) и Trunk (70.7% WR) — абсолютные топы Showdown. Держись в кустах, контролируй периметр.',
  ),
  // Feast or Famine
  15000016: MapTips(
    picks: ['Glowbert', 'Trunk', 'Pierce', 'Meg', 'Doug'],
    bans:  [],
    note:  'Кубы по краям. Быстро набирай кубы и уходи в безопасную зону. Sirius (81.7% WR) — секретный ОП пик.',
  ),

  // ─── DUO SHOWDOWN ─────────────────────────────────────────────────────────────

  // Flooded Mine (most common duo map)
  15000059: MapTips(
    picks: ['Glowbert', 'Pierce', 'Trunk', 'Gigi', 'Edgar'],
    bans:  [],
    note:  'Лучшие пары: Glowbert+Pierce, Edgar+Kit, Edgar+Mortis. Glowbert (70.3% WR) доминирует в дуо. Координируй с партнёром атаки.',
  ),

  // ─── TRIO SHOWDOWN ────────────────────────────────────────────────────────────

  // Cavern Churn (main trio map)
  15000076: MapTips(
    picks: ['Glowbert', 'Gigi', 'Pierce', 'Trunk', 'Jae-yong'],
    bans:  [],
    note:  'Лучшие трио: Buster+Jae-yong+Janet, Berry+Mandy+Sprout. Sirius (75% WR) — топ пик. Координируй атаки — одиночки уязвимы.',
  ),

  // ─── WIPEOUT ─────────────────────────────────────────────────────────────────

  // Parallel Plays
  15000319: MapTips(
    picks: ['Glowbert', 'Pierce', 'Mina', 'Trunk', 'Gigi'],
    bans:  ['Leon', 'Mortis', 'Edgar'],
    note:  'Три параллельных линии. Glowbert (72.8% WR) и Pierce (72.0% WR) — лучшие. Комбо Glowbert+Melodie+Pierce очень сильно.',
  ),
  // Catacombs (Wipeout)
  15001103: MapTips(
    picks: ['Glowbert', 'Pierce', 'Mina', 'Ziggy', 'Otis'],
    bans:  ['Leon', 'Edgar', 'Mortis'],
    note:  'Запутанные катакомбы. Держи линии под контролем. Otis и Ziggy хорошо нейтрализуют одиночных врагов.',
  ),

  // ─── BRAWL HOCKEY ─────────────────────────────────────────────────────────────

  // Below Zero
  15000853: MapTips(
    picks: ['Glowbert', 'Trunk', 'Gigi', 'Finx', 'Mortis'],
    bans:  ['Piper', 'Brock', 'Belle'],
    note:  'Finx — лучший пик хоккея с 70% WR. Mortis незаменим для быстрых голов. Лучшая тройка: Fang+Mortis+Rico.',
  ),
  // Super Center
  15000850: MapTips(
    picks: ['Glowbert', 'Trunk', 'Ziggy', 'Ollie', 'Mortis'],
    bans:  ['Piper', 'Belle', 'Brock'],
    note:  'Широкий центр. Скоростные бравлеры доминируют. Mortis+Rico — классическая связка. Juju и Jae-yong тоже сильны.',
  ),
  // Slippery Slap
  15000851: MapTips(
    picks: ['Mortis', 'Rico', 'Fang', 'Glowbert', 'Colt'],
    bans:  ['Piper', 'Brock', 'Belle'],
    note:  'Скользкая карта требует быстрых отражений. Мобильные бравлеры в преимуществе. Держи защитника у ворот.',
  ),

  // ─── BRAWL ARENA ──────────────────────────────────────────────────────────────

  // Arena Of Glory
  15000900: MapTips(
    picks: ['Gigi', 'Glowbert', 'Trunk', 'Pierce', 'Buster'],
    bans:  ['Leon', 'Mortis', 'Crow'],
    note:  'Gigi (63.2% WR) — лучший пик для Арены. Отличная скорость очистки волн и сайдпуш. Нужен баланс атаки и защиты.',
  ),
  // Mirage Arena
  15000901: MapTips(
    picks: ['Gigi', 'Glowbert', 'Trunk', 'Janet', 'Buster'],
    bans:  ['Leon', 'Crow', 'Mortis'],
    note:  'Лучшие трио: Buster+Jae-yong+Janet. Контролируй волны миньонов и не упусти момент для бэкдора.',
  ),

  // ─── BASKET BRAWL ─────────────────────────────────────────────────────────────

  // Ball Hog
  15000384: MapTips(
    picks: ['Trunk', 'Glowbert', 'Gigi', 'Bea', 'Charlie'],
    bans:  ['Piper', 'Belle', 'Brock'],
    note:  'Bea — лучший пик корзины. Лучшие трио: Bea+Emz+Rico. Trunk и Glowbert имеют высокие WR. Контролируй мяч и не давай врагу подходить к кольцу.',
  ),
  // Pick And Roll
  15000598: MapTips(
    picks: ['Sirius', 'Trunk', 'Glowbert', 'Gigi', 'Bea'],
    bans:  ['El Primo', 'Bull', 'Rosa'],
    note:  'Умеренно открытая карта. Sirius (73.3% WR) — абсолютный топ. Работай командой — одиночные атаки неэффективны.',
  ),

  // ─── SHADOW SMASH ─────────────────────────────────────────────────────────────

  // Dragonroll Reef
  15001005: MapTips(
    picks: ['Bibi', 'Shelly', 'Emz', 'Mortis', 'Colt'],
    bans:  ['Piper', 'Brock', 'Belle'],
    note:  'Shadow Smash: убивай ботов Самурая и собирай их очки. Bibi (70.8% WR) и Edgar (68.0% WR) — мета. Команда Edgar+Emz+Mortis лидирует по победам.',
  ),
  // Wasabi Fortress
  15001006: MapTips(
    picks: ['Bibi', 'Shelly', 'Colt', 'Edgar', 'Emz'],
    bans:  ['Piper', 'Brock', 'Belle'],
    note:  'Закрытая карта. Edgar и Bibi быстро убивают ботов. Держи команду вместе для контроля ботов и защиты от противников.',
  ),

  // ─── KNOCKOUT 5V5 ─────────────────────────────────────────────────────────────

  // Sizzling Chambers
  15000700: MapTips(
    picks: ['Glowbert', 'Pierce', 'Trunk', 'Ziggy', 'Finx'],
    bans:  ['Leon', 'Mortis', 'Edgar'],
    note:  '5v5 Knockout: важна командная работа. Glowbert и Pierce доминируют как и в обычном режиме. Finx раскрывается в масштабных командных боях.',
  ),
  // Crispy Crypt
  15000728: MapTips(
    picks: ['Glowbert', 'Pierce', 'Sirius', 'Ash', 'Gigi'],
    bans:  ['Leon', 'Mortis', 'Edgar'],
    note:  'Закрытые коридоры. Пять игроков создают хаос — нужен бравлер с AoE. Sirius и Gigi отлично работают в тесных пространствах.',
  ),
  // Unhappy Arena
  15000923: MapTips(
    picks: ['Glowbert', 'Trunk', 'Pierce', 'Gigi', 'Meg'],
    bans:  ['Leon', 'Edgar', 'Mortis'],
    note:  'Открытая арена для 5v5. Бравлеры с большой дальностью и AoE контролируют бой. Держи позицию и не расходись в одиночку.',
  ),
  // Survival Of The Meanest
  15000975: MapTips(
    picks: ['Glowbert', 'Pierce', 'Trunk', 'Finx', 'Ziggy'],
    bans:  ['Leon', 'Mortis', 'Edgar'],
    note:  'Хаотичная 5v5 карта. Лучшие пики те же, что в 3v3. Координируй ульты с командой для вайпа противника.',
  ),

  // ─── WIPEOUT 5V5 ─────────────────────────────────────────────────────────────

  // Catacombs (Wipeout 5V5)
  15001104: MapTips(
    picks: ['Glowbert', 'Pierce', 'Mina', 'Trunk', 'Gigi'],
    bans:  ['Leon', 'Mortis', 'Edgar'],
    note:  'Wipeout 5v5: убивай врагов для очков, а не за кристаллы. Glowbert и Pierce — топ мета. Angelo+Mandy+Piper отлично работают в связке.',
  ),

  // ─── BRAWL BALL 5V5 ──────────────────────────────────────────────────────────

  // Freezing Ripples
  15000638: MapTips(
    picks: ['Glowbert', 'Trunk', 'Mortis', 'Rico', 'Gigi'],
    bans:  ['Piper', 'Belle', 'Brock'],
    note:  'Ледяная 5v5 карта. Mortis+Rico — лучшая атакующая пара. Glowbert доминирует в любом формате Brawl Ball. Нужен один хороший защитник.',
  ),
  // Polar Park
  15000910: MapTips(
    picks: ['Glowbert', 'Trunk', 'Gigi', 'Pierce', 'Ziggy'],
    bans:  ['Piper', 'Belle', 'Brock'],
    note:  'Просторный парк. 5v5 формат открывает больше тактик. Используй численное преимущество для флангов и быстрых голов.',
  ),
  // Stockpile Stadium
  15000919: MapTips(
    picks: ['Glowbert', 'Trunk', 'Mortis', 'Rico', 'Finx'],
    bans:  ['Piper', 'Belle', 'Brock'],
    note:  'Стадион с множеством препятствий. Rico рикошетит по стенам. Finx мощен в тесных проходах. Держи правильный ротейшн.',
  ),
  // Siberian Stand Off
  15000971: MapTips(
    picks: ['Glowbert', 'Trunk', 'Gigi', 'Ziggy', 'Bibi'],
    bans:  ['Piper', 'Brock', 'Belle'],
    note:  'Симметричная карта. Команда Bibi+Mortis+Rico с высоким процентом побед. Glowbert и Trunk — незаменимые 5v5 пики.',
  ),
};

/// Returns meta tips for a map by its ID.
/// Returns null if no tips are configured.
MapTips? getMapTips(int mapId) => kMapMetaTips[mapId];
