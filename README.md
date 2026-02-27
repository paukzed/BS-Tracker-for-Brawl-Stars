# BS Tracker

Мобильное приложение для отслеживания статистики игроков, бравлеров и событий в **Brawl Stars**.

Built with Flutter · Node.js proxy · Brawl Stars API

---

## Возможности

- **Поиск игроков** — профиль, трофеи, бравлеры, история боёв
- **Рейтинги** — топ игроков по странам (Глобальный, RU, US, TR, DE, BR, KR, JP)
- **Бравлеры** — полный список с описаниями, гаджетами, звёздными силами и гиперзарядами
- **События** — текущие и предстоящие игровые режимы
- **Карты** — все карты с мета-подсказками (кого брать, кого избегать)
- **Клубы** — поиск и просмотр состава клуба

---

## Стек

| Слой | Технологии |
|---|---|
| Мобильное приложение | Flutter (Dart) |
| Прокси-сервер | Node.js (без фреймворков) |
| API данных | Brawl Stars API, brawlapi.com |
| Кеширование | SharedPreferences (диск) + in-memory |
| Изображения | cached_network_image |

---

## Архитектура

```
Flutter App
    │
    ▼
Node.js Proxy Server (138.124.66.231:3000)
    │
    ├── /api/*        ──▶  api.brawlstars.com/v1
    └── /brawlapi/*   ──▶  api.brawlapi.com/v1
```

Прокси-сервер решает проблему IP-whitelist Brawl Stars API — все запросы проходят через сервер с зарегистрированным IP, токен хранится только на сервере.

---

## Запуск

### Сервер

```bash
cd server
npm install
# создать .env файл
echo "BS_TOKEN=your_token" > .env
echo "PORT=3000" >> .env
node server.js
```

### Приложение

```bash
flutter pub get
flutter run
```

---

## Структура проекта

```
lib/
├── config/          # мета-подсказки карт, описания бравлеров
├── models/          # статистика бравлеров
├── network/         # HTTP клиенты, throttle
├── screens/         # все экраны приложения
├── services/        # Brawl Stars API, кеш бравлеров
├── utils/           # форматирование
├── widgets/         # общие виджеты
└── theme.dart       # цвета

server/
├── server.js        # прокси-сервер
└── .env             # токен и порт (не коммитить)
```

---

## Скриншоты

<p align="center">
  <img src="screenshots/1_search.png" width="18%" />
  <img src="screenshots/2_player.png" width="18%" />
  <img src="screenshots/3_rankings.png" width="18%" />
  <img src="screenshots/4_brawler.png" width="18%" />
  <img src="screenshots/5_brawlers.png" width="18%" />
</p>
<p align="center">
  <img src="screenshots/6_events.png" width="18%" />
  <img src="screenshots/7_maps.png" width="18%" />
</p>

---

## Лицензия

MIT
