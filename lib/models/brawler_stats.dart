// Brawler stats — Power Level 11.
// IDs match Brawlify API exactly (verified against https://api.brawlify.com/v1/brawlers).
class BrawlerStats {
  final int hp;
  final int atk;
  final String atkLabel;
  final int atkProjectiles;
  final int superDmg;
  final String superLabel;
  final int superProjectiles;
  final String range;
  final String superRange;
  final String? hyperchargeName;
  final String? hyperchargeDesc;

  const BrawlerStats({
    required this.hp,
    required this.atk,
    this.atkLabel = 'Урон',
    this.atkProjectiles = 1,
    required this.superDmg,
    this.superLabel = 'Урон супера',
    this.superProjectiles = 1,
    this.range = '',
    this.superRange = '',
    this.hyperchargeName,
    this.hyperchargeDesc,
  });
}

const Map<int, BrawlerStats> brawlerStatsData = {
  // SHELLY            — 16000000
  16000000: BrawlerStats(hp: 7200, atk: 600, atkLabel: 'Урон за 1 дробинку', atkProjectiles: 5, superDmg: 640, superLabel: 'Урон за 1 дробинку супера', superProjectiles: 9, range: '7.67 (Средняя)', superRange: '7.67'),
  // COLT              — 16000001
  16000001: BrawlerStats(hp: 6200, atk: 720, atkLabel: 'Урон за 1 пулю', atkProjectiles: 6, superDmg: 640, superLabel: 'Урон за 1 пулю супера', superProjectiles: 12, range: '11 (Очень большая)', superRange: '11 (Очень большая)'),
  // BULL              — 16000002
  16000002: BrawlerStats(hp: 10000, atk: 800, atkLabel: 'Урон за 1 дробинку', atkProjectiles: 5, superDmg: 1600, superLabel: 'Урон супера', superProjectiles: 1, range: '5 (Короткая)', superRange: '9.33'),
  // BROCK             — 16000003
  16000003: BrawlerStats(hp: 5600, atk: 2600, atkLabel: 'Урон за ракету', superDmg: 2080, superLabel: 'Урон за 1 ракету супера', superProjectiles: 6, range: '10.33 (Очень большая)', superRange: '10 (Очень большая)'),
  // RICO              — 16000004
  16000004: BrawlerStats(hp: 5600, atk: 560, atkLabel: 'Урон за 1 пулю', atkProjectiles: 5, superDmg: 560, superLabel: 'Урон за 1 пулю супера', superProjectiles: 12, range: '9.67 (Большая)', superRange: '10'),
  // SPIKE             — 16000005
  16000005: BrawlerStats(hp: 5200, atk: 1040, atkLabel: 'Урон кактуса + шипы', superDmg: 800, superLabel: 'Урон за тик + замедление', superProjectiles: 1, range: '7.67 (Средняя)', superRange: '7.67'),
  // BARLEY            — 16000006
  16000006: BrawlerStats(hp: 5600, atk: 1360, atkLabel: 'Урон за тик', superDmg: 1360, superLabel: 'Урон за тик супера', superProjectiles: 5, range: '7 (Средняя)', superRange: '8.67'),
  // JESSIE            — 16000007
  16000007: BrawlerStats(hp: 7200, atk: 2240, atkLabel: 'Урон', superDmg: 520, superLabel: 'Урон турели за выстрел', superProjectiles: 1, range: '9 (Большая)', superRange: '5'),
  // NITA              — 16000008
  16000008: BrawlerStats(hp: 9600, atk: 1840, atkLabel: 'Урон', superDmg: 2400, superLabel: 'HP медведя', superProjectiles: 1, range: '5.67 (Средняя)', superRange: '7.33'),
  // DYNAMIKE          — 16000009
  16000009: BrawlerStats(hp: 5200, atk: 1520, atkLabel: 'Урон за 1 шашку', atkProjectiles: 2, superDmg: 4400, superLabel: 'Урон супера', superProjectiles: 1, range: '6.67 (Средняя)', superRange: '7.33'),
  // EL PRIMO          — 16000010
  16000010: BrawlerStats(hp: 11600, atk: 720, atkLabel: 'Урон за 1 удар', atkProjectiles: 4, superDmg: 1600, superLabel: 'Урон супера', superProjectiles: 1, range: '3 (Очень короткая)', superRange: '8.33'),
  // MORTIS            — 16000011
  16000011: BrawlerStats(hp: 7600, atk: 1800, atkLabel: 'Урон за рывок', superDmg: 1800, superLabel: 'Урон/лечение летучей мыши', superProjectiles: 1, range: '2.67 (Очень короткая)', superRange: '9'),
  // CROW              — 16000012
  16000012: BrawlerStats(hp: 4800, atk: 600, atkLabel: 'Урон за 1 кинжал', atkProjectiles: 3, superDmg: 600, superLabel: 'Урон за 1 кинжал супера', superProjectiles: 14, range: '8.33 (Большая)', superRange: '5'),
  // POCO              — 16000013
  16000013: BrawlerStats(hp: 8000, atk: 1320, atkLabel: 'Урон', superDmg: 4200, superLabel: 'Исцеление супера', superProjectiles: 0, range: '7 (Средняя)', superRange: '9'),
  // BO                — 16000014
  16000014: BrawlerStats(hp: 7200, atk: 1160, atkLabel: 'Урон за 1 стрелу', atkProjectiles: 3, superDmg: 2880, superLabel: 'Урон за 1 мину', superProjectiles: 3, range: '9 (Большая)', superRange: '6'),
  // PIPER             — 16000015
  16000015: BrawlerStats(hp: 4800, atk: 3040, atkLabel: 'Макс. урон (дальняя)', superDmg: 600, superLabel: 'Урон за 1 бомбу', superProjectiles: 4, range: '10.33 (Очень большая)', superRange: '6'),
  // PAM               — 16000016
  16000016: BrawlerStats(hp: 9200, atk: 520, atkLabel: 'Урон за 1 пулю', atkProjectiles: 9, superDmg: 640, superLabel: 'Лечение турели/сек', superProjectiles: 0, range: '9 (Большая)', superRange: '3.67'),
  // TARA              — 16000017
  16000017: BrawlerStats(hp: 6400, atk: 840, atkLabel: 'Урон за 1 карту', atkProjectiles: 3, superDmg: 1600, superLabel: 'Урон чёрной дыры', superProjectiles: 1, range: '8 (Большая)', superRange: '7'),
  // DARRYL            — 16000018
  16000018: BrawlerStats(hp: 9200, atk: 624, atkLabel: 'Урон за 1 дробинку (x2 дробовика)', atkProjectiles: 10, superDmg: 800, superLabel: 'Урон при перекатывании', superProjectiles: 1, range: '5.67 (Средняя)', superRange: '7'),
  // PENNY             — 16000019
  16000019: BrawlerStats(hp: 6400, atk: 2160, atkLabel: 'Урон', superDmg: 2400, superLabel: 'Урон ядра мортиры', superProjectiles: 1, range: '9 (Большая)', superRange: '10.33'),
  // FRANK             — 16000020
  16000020: BrawlerStats(hp: 12800, atk: 2400, atkLabel: 'Урон', superDmg: 2400, superLabel: 'Урон + оглушение 1.5с', superProjectiles: 1, range: '5.33 (Средняя)', superRange: '6'),
  // GENE              — 16000021
  16000021: BrawlerStats(hp: 7200, atk: 2000, atkLabel: 'Урон (цельный)', superDmg: 600, superLabel: 'Урон притяжения', superProjectiles: 1, range: '8 (Большая)', superRange: '9'),
  // TICK              — 16000022
  16000022: BrawlerStats(hp: 4800, atk: 1280, atkLabel: 'Урон за 1 мину', atkProjectiles: 3, superDmg: 3200, superLabel: 'Урон головы', superProjectiles: 1, range: '8.67 (Большая)', superRange: 'Авто'),
  // LEON             — 16000023
  16000023: BrawlerStats(hp: 6400, atk: 920, atkLabel: 'Урон за 1 лезвие (ближний)', atkProjectiles: 4, superDmg: 0, superLabel: 'Невидимость на 6 сек', superProjectiles: 0, range: '9.33 (Большая)', superRange: 'Себя'),
  // ROSA              — 16000024
  16000024: BrawlerStats(hp: 10400, atk: 920, atkLabel: 'Урон за 1 удар', atkProjectiles: 3, superDmg: 0, superLabel: 'Щит 70% на 3 сек', superProjectiles: 0, range: '3 (Очень короткая)', superRange: 'Себя'),
  // CARL              — 16000025
  16000025: BrawlerStats(hp: 8800, atk: 1280, atkLabel: 'Урон за пролёт', superDmg: 1000, superLabel: 'Урон/сек при вращении', superProjectiles: 1, range: '7.33 (Средняя)', superRange: '3'),
  // BIBI              — 16000026
  16000026: BrawlerStats(hp: 8400, atk: 2600, atkLabel: 'Урон', superDmg: 2000, superLabel: 'Урон жвачки', superProjectiles: 1, range: '4.33 (Короткая)', superRange: '10+'),
  // 8-BIT             — 16000027
  16000027: BrawlerStats(hp: 9200, atk: 720, atkLabel: 'Урон за 1 пулю', atkProjectiles: 6, superDmg: 0, superLabel: 'Бустер урона (+30%)', superProjectiles: 0, range: '9 (Большая)', superRange: '3'),
  // SANDY             — 16000028
  16000028: BrawlerStats(hp: 7600, atk: 2000, atkLabel: 'Урон', superDmg: 0, superLabel: 'Песчаная буря — невидимость 9с', superProjectiles: 0, range: '7 (Средняя)', superRange: '5'),
  // BEA               — 16000029
  16000029: BrawlerStats(hp: 4800, atk: 2240, atkLabel: 'Обычный выстрел', superDmg: 4480, superLabel: 'Усиленный выстрел', superProjectiles: 1, range: '9 (Большая)', superRange: '9'),
  // EMZ               — 16000030
  16000030: BrawlerStats(hp: 8400, atk: 1000, atkLabel: 'Урон за тик', superDmg: 40, superLabel: 'Замедление + урон/сек', superProjectiles: 1, range: '7 (Средняя)', superRange: '4'),
  // MR. P             — 16000031
  16000031: BrawlerStats(hp: 6400, atk: 1720, atkLabel: 'Урон (чемодан)', superDmg: 0, superLabel: 'Портер-турель', superProjectiles: 0, range: '9 (Большая)', superRange: '10'),
  // MAX               — 16000032
  16000032: BrawlerStats(hp: 6400, atk: 640, atkLabel: 'Урон за 1 пулю', atkProjectiles: 4, superDmg: 0, superLabel: 'Ускорение команды на 4 сек', superProjectiles: 0, range: '8 (Большая)', superRange: 'Вокруг'),
  // JACKY             — 16000034
  16000034: BrawlerStats(hp: 8800, atk: 2600, atkLabel: 'Урон', superDmg: 0, superLabel: 'Притяжение врагов', superProjectiles: 0, range: '4 (Короткая)', superRange: '4'),
  // GALE              — 16000035
  16000035: BrawlerStats(hp: 7200, atk: 640, atkLabel: 'Урон за 1 снежок', atkProjectiles: 6, superDmg: 400, superLabel: 'Урон + отталкивание', superProjectiles: 1, range: '7.33 (Средняя)', superRange: '7.33'),
  // NANI              — 16000036
  16000036: BrawlerStats(hp: 5200, atk: 1400, atkLabel: 'Урон за 1 шарик', atkProjectiles: 3, superDmg: 4000, superLabel: 'Урон Пипа', superProjectiles: 1, range: '8 (Большая)', superRange: 'Управл.'),
  // SPROUT            — 16000037
  16000037: BrawlerStats(hp: 5200, atk: 1840, atkLabel: 'Урон', superDmg: 0, superLabel: 'Стена', superProjectiles: 0, range: '8.33 (Большая)', superRange: '8.33'),
  // SURGE             — 16000038
  16000038: BrawlerStats(hp: 6800, atk: 2800, atkLabel: 'Урон', superDmg: 2000, superLabel: 'Урон приземления + апгрейд', superProjectiles: 1, range: '7 (Средняя)', superRange: '8'),
  // COLETTE           — 16000039
  16000039: BrawlerStats(hp: 7200, atk: 800, atkLabel: 'Мин. урон + 37% HP цели', superDmg: 2000, superLabel: 'Урон пробежки (туда-обратно)', superProjectiles: 1, range: '8.67 (Большая)', superRange: '9'),
  // AMBER             — 16000040
  16000040: BrawlerStats(hp: 6400, atk: 560, atkLabel: 'Урон за 1 огонёк', atkProjectiles: 4, superDmg: 1600, superLabel: 'Урон лужи', superProjectiles: 1, range: '7.67 (Средняя)', superRange: '8'),
  // LOU               — 16000041
  16000041: BrawlerStats(hp: 6000, atk: 800, atkLabel: 'Урон за 1 снежок', atkProjectiles: 3, superDmg: 0, superLabel: 'Ледяная зона', superProjectiles: 0, range: '7.33 (Средняя)', superRange: '7'),
  // BYRON             — 16000042
  16000042: BrawlerStats(hp: 5200, atk: 840, atkLabel: 'Урон/лечение за тик (3 тика)', superDmg: 1200, superLabel: 'Урон/лечение за тик (3 тика)', superProjectiles: 1, range: '10 (Очень большая)', superRange: '10'),
  // EDGAR             — 16000043
  16000043: BrawlerStats(hp: 5200, atk: 1512, atkLabel: 'Урон за 2 удара (вампиризм)', atkProjectiles: 2, superDmg: 0, superLabel: 'Прыжок', superProjectiles: 0, range: '3 (Очень короткая)', superRange: '7.33'),
  // RUFFS             — 16000044
  16000044: BrawlerStats(hp: 5600, atk: 1000, atkLabel: 'Урон за 1 пулю (рикошет)', atkProjectiles: 2, superDmg: 0, superLabel: 'Припасы: +700 HP союзнику', superProjectiles: 0, range: '8.33 (Большая)', superRange: '10+'),
  // STU               — 16000045
  16000045: BrawlerStats(hp: 5600, atk: 1240, atkLabel: 'Урон (2 пули)', atkProjectiles: 2, superDmg: 0, superLabel: 'Рывок + огненный след', superProjectiles: 0, range: '8 (Большая)', superRange: '3'),
  // BELLE             — 16000046
  16000046: BrawlerStats(hp: 5200, atk: 2080, atkLabel: 'Урон (рикошет)', superDmg: 0, superLabel: 'Метка: +35% урона по цели', superProjectiles: 1, range: '10 (Очень большая)', superRange: '10'),
  // SQUEAK            — 16000047
  16000047: BrawlerStats(hp: 6000, atk: 2200, atkLabel: 'Урон бомбы', superDmg: 2600, superLabel: 'Урон за 1 бомбу супера', superProjectiles: 6, range: '8 (Большая)', superRange: '8'),
  // GROM              — 16000048
  16000048: BrawlerStats(hp: 5600, atk: 2200, atkLabel: 'Урон за бомбу', superDmg: 1800, superLabel: 'Урон за 1 бомбу супера', superProjectiles: 4, range: '8 (Большая)', superRange: '8'),
  // BUZZ              — 16000049
  16000049: BrawlerStats(hp: 7600, atk: 2000, atkLabel: 'Урон (круговой)', superDmg: 1400, superLabel: 'Урон + оглушение 1с', superProjectiles: 1, range: '4 (Короткая)', superRange: '8'),
  // GRIFF             — 16000050
  16000050: BrawlerStats(hp: 7200, atk: 560, atkLabel: 'Урон за 1 монету', atkProjectiles: 5, superDmg: 560, superLabel: 'Урон за 1 банкноту', superProjectiles: 9, range: '8 (Большая)', superRange: '8.67'),
  // ASH               — 16000051
  16000051: BrawlerStats(hp: 9200, atk: 1200, atkLabel: 'Урон', superDmg: 200, superLabel: 'Урон робо-крысы', superProjectiles: 5, range: '4.33 (Короткая)', superRange: '10+'),
  // MEG               — 16000052
  16000052: BrawlerStats(hp: 4400, atk: 720, atkLabel: 'Урон за 1 пулю', atkProjectiles: 2, superDmg: 0, superLabel: 'Робот (4800 HP)', superProjectiles: 0, range: '7 (Средняя)', superRange: 'Себя'),
  // LOLA              — 16000053
  16000053: BrawlerStats(hp: 5600, atk: 880, atkLabel: 'Урон за 1 снаряд', atkProjectiles: 4, superDmg: 0, superLabel: 'Двойник', superProjectiles: 0, range: '8.33 (Большая)', superRange: '8.33'),
  // FANG              — 16000054
  16000054: BrawlerStats(hp: 7200, atk: 2400, atkLabel: 'Урон (ботинок)', superDmg: 2400, superLabel: 'Урон удара ногой', superProjectiles: 1, range: '7 (Средняя)', superRange: '8'),
  // EVE               — 16000056
  16000056: BrawlerStats(hp: 5200, atk: 960, atkLabel: 'Урон за яйцо', atkProjectiles: 3, superDmg: 0, superLabel: 'Детёныш', superProjectiles: 0, range: '7.67 (Средняя)', superRange: '7.67'),
  // JANET             — 16000057
  16000057: BrawlerStats(hp: 7200, atk: 2160, atkLabel: 'Урон', superDmg: 400, superLabel: 'Урон бомб при полёте', superProjectiles: 1, range: '8 (Большая)', superRange: 'Полёт'),
  // BONNIE            — 16000058
  16000058: BrawlerStats(hp: 8400, atk: 2800, atkLabel: 'Урон (пушка)', superDmg: 2000, superLabel: 'Урон приземления', superProjectiles: 1, range: '9 / 3 (ближняя)', superRange: '8'),
  // OTIS              — 16000059
  16000059: BrawlerStats(hp: 6800, atk: 800, atkLabel: 'Урон за 1 каплю', atkProjectiles: 3, superDmg: 0, superLabel: 'Заглушение на 3 сек', superProjectiles: 1, range: '8 (Большая)', superRange: '8'),
  // SAM               — 16000060
  16000060: BrawlerStats(hp: 8400, atk: 2800, atkLabel: 'Урон кулака', superDmg: 0, superLabel: 'Бросок кулака', superProjectiles: 0, range: '4 (Короткая)', superRange: '8'),
  // GUS               — 16000061
  16000061: BrawlerStats(hp: 5600, atk: 1400, atkLabel: 'Урон', superDmg: 0, superLabel: 'Призрак-щит', superProjectiles: 1, range: '7.33 (Средняя)', superRange: '7.33'),
  // BUSTER            — 16000062
  16000062: BrawlerStats(hp: 8400, atk: 1080, atkLabel: 'Урон за 1 пулю', atkProjectiles: 5, superDmg: 0, superLabel: 'Щит поглощения', superProjectiles: 0, range: '8 (Большая)', superRange: '3'),
  // CHESTER           — 16000063
  16000063: BrawlerStats(hp: 6000, atk: 1760, atkLabel: 'Урон (случайная атака)', superDmg: 0, superLabel: 'Случайный супер', superProjectiles: 0, range: '7.67 (Средняя)', superRange: 'Случайно'),
  // GRAY              — 16000064
  16000064: BrawlerStats(hp: 6400, atk: 1560, atkLabel: 'Урон', superDmg: 0, superLabel: 'Портал', superProjectiles: 0, range: '7 (Средняя)', superRange: '10+'),
  // MANDY             — 16000065
  16000065: BrawlerStats(hp: 5200, atk: 2400, atkLabel: 'Урон (фокус)', superDmg: 400, superLabel: 'Урон за тик луча', superProjectiles: 1, range: '10.67 (Очень большая)', superRange: '10.67'),
  // R-T               — 16000066
  16000066: BrawlerStats(hp: 6800, atk: 800, atkLabel: 'Урон за 1 луч', atkProjectiles: 2, superDmg: 0, superLabel: 'Разделение на 2 части', superProjectiles: 0, range: '9 (Большая)', superRange: 'Себя'),
  // WILLOW            — 16000067
  16000067: BrawlerStats(hp: 6000, atk: 1400, atkLabel: 'Урон', superDmg: 0, superLabel: 'Одержимость (контроль врага)', superProjectiles: 1, range: '7.67 (Средняя)', superRange: '7.67'),
  // MAISIE            — 16000068
  16000068: BrawlerStats(hp: 6400, atk: 1800, atkLabel: 'Урон', superDmg: 4000, superLabel: 'Урон выстрела', superProjectiles: 1, range: '8 (Большая)', superRange: '10'),
  // HANK              — 16000069
  16000069: BrawlerStats(hp: 8400, atk: 1000, atkLabel: 'Урон водяного шара (макс.)', superDmg: 400, superLabel: 'Урон при надувании', superProjectiles: 1, range: '8 (Большая)', superRange: '9'),
  // CORDELIUS         — 16000070
  16000070: BrawlerStats(hp: 6400, atk: 1600, atkLabel: 'Урон', superDmg: 0, superLabel: 'Теневой мир на 5 сек', superProjectiles: 1, range: '7 (Средняя)', superRange: '7'),
  // DOUG              — 16000071
  16000071: BrawlerStats(hp: 8000, atk: 1200, atkLabel: 'Урон/лечение хот-дога', superDmg: 1000, superLabel: 'Лечение стола/сек', superProjectiles: 0, range: '6.67 (Средняя)', superRange: '4'),
  // PEARL             — 16000072
  16000072: BrawlerStats(hp: 6400, atk: 1600, atkLabel: 'Урон', superDmg: 800, superLabel: 'Урон за тик (жар)', superProjectiles: 1, range: '7.33 (Средняя)', superRange: '3'),
  // CHUCK             — 16000073
  16000073: BrawlerStats(hp: 8000, atk: 880, atkLabel: 'Урон за 1 чемодан', atkProjectiles: 3, superDmg: 0, superLabel: 'Рельсы', superProjectiles: 0, range: '7.67 (Средняя)', superRange: '10+'),
  // CHARLIE           — 16000074
  16000074: BrawlerStats(hp: 5600, atk: 1920, atkLabel: 'Урон', superDmg: 0, superLabel: 'Кокон (обездвиживание)', superProjectiles: 1, range: '7.67 (Средняя)', superRange: '7.67'),
  // MICO              — 16000075
  16000075: BrawlerStats(hp: 6400, atk: 1680, atkLabel: 'Урон', superDmg: 1200, superLabel: 'Урон при приземлении', superProjectiles: 1, range: '4 (Короткая)', superRange: '7'),
  // KIT               — 16000076
  16000076: BrawlerStats(hp: 5200, atk: 1400, atkLabel: 'Урон', superDmg: 0, superLabel: 'Прикрепление к союзнику', superProjectiles: 0, range: '5 (Короткая)', superRange: '7'),
  // LARRY & LAWRIE    — 16000077
  16000077: BrawlerStats(hp: 4000, atk: 400, atkLabel: 'Урон за 1 пулю', atkProjectiles: 3, superDmg: 0, superLabel: 'Запуск Лоури (3000 HP)', superProjectiles: 0, range: '8 (Большая)', superRange: '8'),
  // MELODIE           — 16000078
  16000078: BrawlerStats(hp: 6400, atk: 1400, atkLabel: 'Урон за ноту', superDmg: 600, superLabel: 'Урон вращающейся ноты', superProjectiles: 3, range: '7 (Средняя)', superRange: '3'),
  // ANGELO            — 16000079
  16000079: BrawlerStats(hp: 5200, atk: 2400, atkLabel: 'Урон стрелы', superDmg: 600, superLabel: 'Урон ядовитой зоны/тик', superProjectiles: 1, range: '9 (Большая)', superRange: '7'),
  // DRACO             — 16000080
  16000080: BrawlerStats(hp: 9200, atk: 800, atkLabel: 'Урон за 1 огонёк', atkProjectiles: 4, superDmg: 4000, superLabel: 'Урон полёта', superProjectiles: 1, range: '4.33 (Короткая)', superRange: '9'),
  // LILY              — 16000081
  16000081: BrawlerStats(hp: 5600, atk: 2200, atkLabel: 'Урон', superDmg: 2000, superLabel: 'Урон рывка', superProjectiles: 1, range: '7.67 (Средняя)', superRange: '7'),
  // BERRY             — 16000082
  16000082: BrawlerStats(hp: 6800, atk: 800, atkLabel: 'Урон за 1 ягоду', atkProjectiles: 3, superDmg: 600, superLabel: 'Урон зоны за тик', superProjectiles: 1, range: '8 (Большая)', superRange: '8'),
  // CLANCY            — 16000083
  16000083: BrawlerStats(hp: 6800, atk: 600, atkLabel: 'Урон за 1 рыбку', atkProjectiles: 5, superDmg: 0, superLabel: 'Призыв юнитов', superProjectiles: 0, range: '7.67 (Средняя)', superRange: '7.67'),
  // MOE               — 16000084
  16000084: BrawlerStats(hp: 6400, atk: 2200, atkLabel: 'Урон', superDmg: 1600, superLabel: 'Урон мины', superProjectiles: 3, range: '7 (Средняя)', superRange: '8'),
  // KENJI             — 16000085
  16000085: BrawlerStats(hp: 8400, atk: 2800, atkLabel: 'Урон', superDmg: 2400, superLabel: 'Урон рывка', superProjectiles: 1, range: '4.33 (Короткая)', superRange: '7.33'),
  // SHADE             — 16000086
  16000086: BrawlerStats(hp: 5600, atk: 2000, atkLabel: 'Урон', superDmg: 0, superLabel: 'Тень (телепортация)', superProjectiles: 0, range: '6.67 (Средняя)', superRange: '10+'),
  // JUJU              — 16000087
  16000087: BrawlerStats(hp: 5600, atk: 1200, atkLabel: 'Урон', superDmg: 600, superLabel: 'Урон проклятия за тик', superProjectiles: 1, range: '8 (Большая)', superRange: '8'),
  // BUZZ LIGHTYEAR    — 16000088
  16000088: BrawlerStats(hp: 7200, atk: 1600, atkLabel: 'Урон', superDmg: 2000, superLabel: 'Урон супера', superProjectiles: 1, range: '7 (Средняя)', superRange: '8'),
  // MEEPLE            — 16000089
  16000089: BrawlerStats(hp: 6400, atk: 1600, atkLabel: 'Урон', superDmg: 1200, superLabel: 'Урон поля', superProjectiles: 1, range: '8 (Большая)', superRange: '8'),
  // OLLIE             — 16000090
  16000090: BrawlerStats(hp: 7200, atk: 1800, atkLabel: 'Урон', superDmg: 2000, superLabel: 'Урон супера', superProjectiles: 1, range: '7 (Средняя)', superRange: '8'),
  // LUMI              — 16000091
  16000091: BrawlerStats(hp: 6000, atk: 1400, atkLabel: 'Урон', superDmg: 1600, superLabel: 'Урон супера', superProjectiles: 1, range: '8 (Большая)', superRange: '8'),
  // FINX              — 16000092
  16000092: BrawlerStats(hp: 6800, atk: 1600, atkLabel: 'Урон', superDmg: 2000, superLabel: 'Урон супера', superProjectiles: 1, range: '7.67 (Средняя)', superRange: '8'),
  // JAE-YONG          — 16000093
  16000093: BrawlerStats(hp: 7600, atk: 2000, atkLabel: 'Урон', superDmg: 2400, superLabel: 'Урон супера', superProjectiles: 1, range: '7 (Средняя)', superRange: '8'),
  // KAZE              — 16000094
  16000094: BrawlerStats(hp: 6400, atk: 1800, atkLabel: 'Урон', superDmg: 2000, superLabel: 'Урон супера', superProjectiles: 1, range: '8 (Большая)', superRange: '8'),
  // ALLI              — 16000095
  16000095: BrawlerStats(hp: 6800, atk: 1600, atkLabel: 'Урон', superDmg: 1800, superLabel: 'Урон супера', superProjectiles: 1, range: '7.67 (Средняя)', superRange: '8'),
  // TRUNK             — 16000096
  16000096: BrawlerStats(hp: 8800, atk: 2000, atkLabel: 'Урон', superDmg: 2400, superLabel: 'Урон супера', superProjectiles: 1, range: '5 (Короткая)', superRange: '8'),
  // MINA              — 16000097
  16000097: BrawlerStats(hp: 5600, atk: 1400, atkLabel: 'Урон', superDmg: 1600, superLabel: 'Урон супера', superProjectiles: 1, range: '8.33 (Большая)', superRange: '8'),
  // ZIGGY             — 16000098
  16000098: BrawlerStats(hp: 6400, atk: 1600, atkLabel: 'Урон', superDmg: 2000, superLabel: 'Урон супера', superProjectiles: 1, range: '7 (Средняя)', superRange: '8'),
  // PIERCE            — 16000099
  16000099: BrawlerStats(hp: 7200, atk: 2000, atkLabel: 'Урон', superDmg: 2400, superLabel: 'Урон супера', superProjectiles: 1, range: '8 (Большая)', superRange: '9'),
  // GIGI              — 16000100
  16000100: BrawlerStats(hp: 6000, atk: 1400, atkLabel: 'Урон', superDmg: 1600, superLabel: 'Урон супера', superProjectiles: 1, range: '7.67 (Средняя)', superRange: '8'),
  // GLOWBERT          — 16000101
  16000101: BrawlerStats(hp: 7200, atk: 1800, atkLabel: 'Урон', superDmg: 2000, superLabel: 'Урон супера', superProjectiles: 1, range: '7 (Средняя)', superRange: '8'),
  // SIRIUS            — 16000102
  16000102: BrawlerStats(hp: 6800, atk: 1800, atkLabel: 'Урон', superDmg: 2200, superLabel: 'Урон супера', superProjectiles: 1, range: '8.33 (Большая)', superRange: '9'),
  // NAJIA             — 16000103
  16000103: BrawlerStats(hp: 6400, atk: 1600, atkLabel: 'Урон', superDmg: 2000, superLabel: 'Урон супера', superProjectiles: 1, range: '7.67 (Средняя)', superRange: '8'),
};

const Map<String, int> brawlerNameToId = {
  'SHELLY': 16000000,
  'COLT': 16000001,
  'BULL': 16000002,
  'BROCK': 16000003,
  'RICO': 16000004,
  'SPIKE': 16000005,
  'BARLEY': 16000006,
  'JESSIE': 16000007,
  'NITA': 16000008,
  'DYNAMIKE': 16000009,
  'EL PRIMO': 16000010,
  'MORTIS': 16000011,
  'CROW': 16000012,
  'POCO': 16000013,
  'BO': 16000014,
  'PIPER': 16000015,
  'PAM': 16000016,
  'TARA': 16000017,
  'DARRYL': 16000018,
  'PENNY': 16000019,
  'FRANK': 16000020,
  'GENE': 16000021,
  'TICK': 16000022,
  'LEON': 16000023,
  'ROSA': 16000024,
  'CARL': 16000025,
  'BIBI': 16000026,
  '8-BIT': 16000027,
  'SANDY': 16000028,
  'BEA': 16000029,
  'EMZ': 16000030,
  'MR. P': 16000031,
  'MAX': 16000032,
  'JACKY': 16000034,
  'GALE': 16000035,
  'NANI': 16000036,
  'SPROUT': 16000037,
  'SURGE': 16000038,
  'COLETTE': 16000039,
  'AMBER': 16000040,
  'LOU': 16000041,
  'BYRON': 16000042,
  'EDGAR': 16000043,
  'RUFFS': 16000044, 'COLONEL RUFFS': 16000044,
  'STU': 16000045,
  'BELLE': 16000046,
  'SQUEAK': 16000047,
  'GROM': 16000048,
  'BUZZ': 16000049,
  'GRIFF': 16000050,
  'ASH': 16000051,
  'MEG': 16000052,
  'LOLA': 16000053,
  'FANG': 16000054,
  'EVE': 16000056,
  'JANET': 16000057,
  'BONNIE': 16000058,
  'OTIS': 16000059,
  'SAM': 16000060,
  'GUS': 16000061,
  'BUSTER': 16000062,
  'CHESTER': 16000063,
  'GRAY': 16000064,
  'MANDY': 16000065,
  'R-T': 16000066,
  'WILLOW': 16000067,
  'MAISIE': 16000068,
  'HANK': 16000069,
  'CORDELIUS': 16000070,
  'DOUG': 16000071,
  'PEARL': 16000072,
  'CHUCK': 16000073,
  'CHARLIE': 16000074,
  'MICO': 16000075,
  'KIT': 16000076,
  'LARRY & LAWRIE': 16000077,
  'MELODIE': 16000078,
  'ANGELO': 16000079,
  'DRACO': 16000080,
  'LILY': 16000081,
  'BERRY': 16000082,
  'CLANCY': 16000083,
  'MOE': 16000084,
  'KENJI': 16000085,
  'SHADE': 16000086,
  'JUJU': 16000087,
  'BUZZ LIGHTYEAR': 16000088,
  'MEEPLE': 16000089,
  'OLLIE': 16000090,
  'LUMI': 16000091,
  'FINX': 16000092,
  'JAE-YONG': 16000093, 'JAE YONG': 16000093,
  'KAZE': 16000094,
  'ALLI': 16000095,
  'TRUNK': 16000096,
  'MINA': 16000097,
  'ZIGGY': 16000098,
  'PIERCE': 16000099,
  'GIGI': 16000100,
  'GLOWBERT': 16000101,
  'SIRIUS': 16000102,
  'NAJIA': 16000103,
};

final BrawlerStats _fallbackStats = BrawlerStats(
  hp: 6000,
  atk: 1200,
  superDmg: 1000,
  range: '?',
  superRange: '?',
);

BrawlerStats getBrawlerStats(int id) => brawlerStatsData[id] ?? _fallbackStats;

BrawlerStats getBrawlerStatsByName(String name) {
  final key = name.toUpperCase().trim();
  final id = brawlerNameToId[key];
  if (id != null) return brawlerStatsData[id] ?? _fallbackStats;
  return _fallbackStats;
}
