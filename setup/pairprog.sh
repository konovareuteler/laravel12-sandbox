#!/usr/bin/env bash
# Helper-Script fuer das Pair-Programming-Setup.
#
# Befehle:
#   start      Stack hochfahren (docker compose up -d)
#   stop       Stack herunterfahren + Volumes loeschen (docker compose down -v)
#   rebuild    Image neu bauen (mit Pull) und Container ersetzen
#
# Beispiele:
#   ./pairprog.sh start
#   ./pairprog.sh stop
#   ./pairprog.sh rebuild

set -euo pipefail

cd "$(dirname "$0")"

DOCKER_INSTALL_URL="https://docs.docker.com/desktop/"

usage() {
  cat <<EOF
Usage: $0 <command>

Commands:
  start      Docker pruefen und Stack hochfahren (docker compose up -d)
  stop       Stack herunterfahren und Volumes loeschen (docker compose down -v)
  rebuild    Image neu bauen (mit aktuellem Base-Image) und Container ersetzen

Working dir: $(pwd)
EOF
}

check_docker() {
  if ! command -v docker >/dev/null 2>&1; then
    echo "Fehler: docker ist nicht installiert." >&2
    echo "Installation: ${DOCKER_INSTALL_URL}" >&2
    exit 1
  fi
  if ! docker compose version >/dev/null 2>&1; then
    echo "Fehler: 'docker compose' Plugin nicht verfuegbar." >&2
    echo "Installation: ${DOCKER_INSTALL_URL}" >&2
    exit 1
  fi
  if ! docker info >/dev/null 2>&1; then
    echo "Fehler: Docker-Daemon laeuft nicht (oder kein Zugriff)." >&2
    echo "Docker Desktop starten oder Docker-Dienst aktivieren." >&2
    exit 1
  fi
}

cmd_start() {
  check_docker

  if [[ ! -d app/vendor ]]; then
    echo ">>> vendor/ fehlt - composer install (einmaliger Container-Run)"
    docker compose run --rm --no-deps app composer install \
      --prefer-dist --no-interaction --no-progress
  fi

  echo ">>> docker compose up -d"
  docker compose up -d
  echo
  echo "Stack laeuft. Status:"
  docker compose ps
}

cmd_stop() {
  check_docker
  echo ">>> docker compose down -v"
  docker compose down -v
  echo "Volumes und Container entfernt."
}

cmd_rebuild() {
  check_docker
  echo ">>> docker compose build --pull --no-cache app"
  docker compose build --pull --no-cache app
  echo ">>> docker compose up -d --force-recreate app"
  docker compose up -d --force-recreate app
  echo
  echo "App-Container neu gebaut und ersetzt. Status:"
  docker compose ps
}

case "${1:-}" in
  start|up)        cmd_start ;;
  stop|down)       cmd_stop ;;
  rebuild|update)  cmd_rebuild ;;
  -h|--help|help|"") usage ;;
  *)
    echo "Unbekanntes Kommando: $1" >&2
    usage
    exit 1
    ;;
esac
