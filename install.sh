#!/usr/bin/env bash
# Radiar — instalador de uma linha para Linux
#   curl -fsSL https://raw.githubusercontent.com/BrunoTv01/radiar/main/install.sh | sudo bash
# Porta diferente:
#   curl -fsSL https://raw.githubusercontent.com/BrunoTv01/radiar/main/install.sh | sudo RADIAR_PORTA=80 bash
set -euo pipefail

REPO="${RADIAR_REPO:-BrunoTv01/radiar}"
BRANCH="${RADIAR_BRANCH:-main}"
DIR="${RADIAR_DIR:-/opt/radiar}"
PORTA="${RADIAR_PORTA:-8080}"

ok()   { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
erro() { printf '\033[1;31mERRO:\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || erro "rode como root: ... | sudo bash"

# Gerenciador de pacotes da distribuição
if   command -v apt-get >/dev/null 2>&1; then PM=apt
elif command -v dnf     >/dev/null 2>&1; then PM=dnf
elif command -v yum     >/dev/null 2>&1; then PM=yum
elif command -v zypper  >/dev/null 2>&1; then PM=zypper
elif command -v apk     >/dev/null 2>&1; then PM=apk
else PM=""; fi

instalar() {  # instalar pacote1 pacote2 ...
  case "$PM" in
    apt)    DEBIAN_FRONTEND=noninteractive apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "$@" ;;
    dnf)    dnf install -y -q "$@" ;;
    yum)    yum install -y -q "$@" ;;
    zypper) zypper -n -q install "$@" ;;
    apk)    apk add -q "$@" ;;
    *)      return 1 ;;
  esac
}

# 0. Pré-requisitos
for p in curl tar; do
  command -v "$p" >/dev/null 2>&1 || { ok "Instalando $p"; instalar "$p" || erro "instale o $p manualmente"; }
done

# 1. Docker (instalado automaticamente se faltar)
if ! command -v docker >/dev/null 2>&1; then
  ok "Docker não encontrado — instalando"
  if ! curl -fsSL https://get.docker.com | sh; then
    ok "Instalador oficial falhou — usando o pacote da distribuição"
    case "$PM" in
      apt)    instalar docker.io && (instalar docker-compose-v2 || instalar docker-compose-plugin || true) ;;
      dnf|yum) instalar docker || instalar moby-engine || true ;;
      zypper) instalar docker docker-compose || true ;;
      apk)    instalar docker docker-cli-compose || true ;;
    esac
  fi
  command -v docker >/dev/null 2>&1 || erro "não foi possível instalar o Docker automaticamente"
fi
ok "Docker: $(docker --version 2>/dev/null)"

# Serviço do Docker ligado e iniciando com o sistema
systemctl enable --now docker >/dev/null 2>&1 || service docker start >/dev/null 2>&1 || rc-service docker start >/dev/null 2>&1 || true
for _ in $(seq 1 15); do docker info >/dev/null 2>&1 && break; sleep 1; done
docker info >/dev/null 2>&1 || erro "o serviço do Docker não está rodando (tente: systemctl status docker)"

# Plugin docker compose (opcional; sem ele usamos docker run)
if ! docker compose version >/dev/null 2>&1; then
  ok "Instalando o plugin docker compose"
  case "$PM" in
    apt) instalar docker-compose-plugin || instalar docker-compose-v2 || true ;;
    dnf|yum) instalar docker-compose-plugin || true ;;
    zypper) instalar docker-compose || true ;;
    apk) instalar docker-cli-compose || true ;;
  esac
fi

# 2. Código
ok "Baixando ${REPO}@${BRANCH} para ${DIR}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
curl -fsSL "https://codeload.github.com/${REPO}/tar.gz/refs/heads/${BRANCH}" -o "$TMP/radiar.tgz" \
  || erro "não foi possível baixar o repositório (ele é público?)"
mkdir -p "$TMP/src"
tar -xzf "$TMP/radiar.tgz" -C "$TMP/src" --strip-components=1
mkdir -p "$DIR"
cp -a "$TMP/src/." "$DIR/"
cd "$DIR"

# 3. Contêiner
ok "Construindo e iniciando (porta ${PORTA})"
if docker compose version >/dev/null 2>&1; then
  RADIAR_PORTA="$PORTA" docker compose up -d --build
else
  docker build -t radiar:latest .
  docker rm -f radiar >/dev/null 2>&1 || true
  docker run -d --name radiar --restart unless-stopped -p "${PORTA}:80" radiar:latest
fi

# 4. Verificação
for _ in $(seq 1 30); do
  if curl -fsS "http://127.0.0.1:${PORTA}/saude" >/dev/null 2>&1; then
    IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
    echo
    ok "Radiar instalado e rodando"
    echo "    Neste servidor:  http://localhost:${PORTA}"
    [ -n "${IP:-}" ] && echo "    Na rede:         http://${IP}:${PORTA}"
    echo "    Atualizar:       rode o mesmo comando de novo"
    echo "    Remover:         cd ${DIR} && docker compose down"
    exit 0
  fi
  sleep 1
done
erro "o contêiner subiu mas não respondeu em 30 s — veja: docker logs radiar"
