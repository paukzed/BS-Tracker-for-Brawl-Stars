# Brawl Stars API Proxy

Простой прокси-сервер на Node.js для обхода IP-ограничений официального Brawl Stars API.

## Установка Node.js

Скачай и установи с https://nodejs.org (выбирай LTS).  
После установки перезапусти PowerShell и проверь:
```
node -v
```

## Запуск

```powershell
# В папке server/
$env:BS_TOKEN="твой_токен_из_dev.brawlstars.com"
node server.js
```

Или создай файл `.env` рядом с `server.js` и добавь туда:
```
BS_TOKEN=твой_токен
PORT=3000
```
Затем установи пакет dotenv и подключи его (см. ниже).

## Маршруты

| Запрос к серверу                     | Куда проксируется                             |
|--------------------------------------|-----------------------------------------------|
| `GET /api/player/:tag`               | `BS /players/%23TAG`                          |
| `GET /api/player/:tag/battlelog`     | `BS /players/%23TAG/battlelog`                |
| `GET /api/club/:tag`                 | `BS /clubs/%23TAG`                            |
| `GET /api/brawlers`                  | `BS /brawlers`                                |
| `GET /api/rankings/:country`         | `BS /rankings/:country/players`               |
| `GET /brawlapi/*`                    | `https://api.brawlapi.com/v1/*`               |

Пример:
```
http://localhost:3000/api/player/2PP
http://localhost:3000/api/rankings/RU
http://localhost:3000/brawlapi/events
```

## Изменение базового URL в Flutter

В `lib/services/brawl_api.dart` замени:
```dart
static const _b = 'https://api.brawlstars.com/v1';
```
на:
```dart
static const _b = 'http://10.0.2.2:3000/api';   // Android-эмулятор
// или
static const _b = 'http://localhost:3000/api';    // веб / десктоп
// или
static const _b = 'http://192.168.x.x:3000/api'; // реальное устройство (локальный IP)
```

И аналогично brawlapi-запросы направляй на `http://localhost:3000/brawlapi/...`.
