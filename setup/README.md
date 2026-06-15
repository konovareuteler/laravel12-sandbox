# Setup

Lokales Docker-Setup mit PHP 8.4, Laravel 12 und MySQL 8.

## Was drin ist

```
setup/
  pairprog.sh                  Helper-Script: start / stop / rebuild
  docker-compose.yml           PHP-App + MySQL
  .env                         Compose-Env (DB-Creds, APP_KEY)
  docker/app/Dockerfile        PHP 8.4-FPM Alpine
  app/                         Laravel 12 Skeleton
```

## Ports

| Service     | Container-Port | Host-Port |
| ----------- | -------------- | --------- |
| MySQL       | 3306           | **13306** |
| App (HTTP)  | 8080           | **18080** |

## pairprog.sh

```bash
cd setup
./pairprog.sh start      # Stack hochfahren (docker compose up -d)
./pairprog.sh stop       # Stack runter + Volumes loeschen (docker compose down -v)
./pairprog.sh rebuild    # Image neu bauen (mit Pull des Base-Image) + Container ersetzen
./pairprog.sh help       # Uebersicht
```

`pairprog.sh start` prueft, ob Docker und das `docker compose` Plugin
installiert sind. Falls nicht, verweist es auf
<https://docs.docker.com/desktop/>.

Aliase: `up` = `start`, `down` = `stop`, `update` = `rebuild`.

## Verifikation

Nach `./pairprog.sh start`:

```bash
curl http://localhost:18080/api/hello-world
```

Erwartet wird ein JSON mit `"connection": true`. Das bedeutet: Docker
laeuft, der App-Container redet mit der DB.

Beispiel:

```json
{"message":"Hello, world!","now":"...","database":{"connection":true,"users_table_exists":false,"users_count":null},"healthy":false}
```

`users_table_exists: false` ist erwartet - die DB ist initial leer.

## Container-Operationen

```bash
docker compose ps                       # Status
docker compose logs -f app              # App-Logs verfolgen
docker compose exec app sh              # Shell im App-Container
docker compose exec db sh               # Shell im DB-Container
```

MySQL CLI vom Host (z.B. fuer TablePlus / DBeaver):

```bash
mysql -h 127.0.0.1 -P 13306 -u pairprog -ppairprog pairprog
```

## Troubleshooting

- **Port 13306 oder 18080 belegt**: pruefen mit `lsof -i :13306` bzw.
  `lsof -i :18080`. Falls noetig in `docker-compose.yml` hochzaehlen.
- **App-Container exit nach Start**: Logs pruefen mit
  `docker compose logs app`. `php artisan serve` braucht ein
  intaktes Laravel in `/app`.
- **`Access denied for user 'pairprog'`**: altes Volume mit anderen
  Credentials. `./pairprog.sh stop` und neu hoch.
- **PHP-Extension laedt nicht**: pruefen mit
  `docker compose exec app php -m`. Erwartet: gd, intl, zip,
  pdo_mysql, bcmath, opcache.
- **Docker nicht installiert**: <https://docs.docker.com/desktop/>.
