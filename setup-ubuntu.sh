#!/bin/bash
# ─────────────────────────────────────────────────────────────
# Sovereign — Script de Setup do Servidor Ubuntu 22.04/24.04
# Execute como root ou com sudo: sudo bash setup-ubuntu.sh
# ─────────────────────────────────────────────────────────────
set -e

echo "==> [1/5] Atualizando o sistema..."
apt-get update -y && apt-get upgrade -y
apt-get install -y curl git ufw fail2ban

echo "==> [2/5] Instalando Docker..."
# Remove versões antigas se existirem
apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

# Instala via script oficial
curl -fsSL https://get.docker.com | sh

# Adiciona o usuário atual ao grupo docker (não precisa de sudo para rodar docker)
SUDO_USER_HOME=$(eval echo ~${SUDO_USER:-$USER})
usermod -aG docker ${SUDO_USER:-$USER}

echo "==> [3/5] Instalando Docker Compose v2..."
COMPOSE_VERSION="v2.27.0"
mkdir -p /usr/local/lib/docker/cli-plugins
curl -SL "https://github.com/docker/compose/releases/download/${COMPOSE_VERSION}/docker-compose-linux-x86_64" \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

docker compose version

echo "==> [4/5] Configurando Firewall (UFW)..."
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh       # porta 22
ufw allow http      # porta 80
ufw allow https     # porta 443
ufw --force enable
ufw status

echo "==> [5/5] Habilitando fail2ban (proteção SSH)..."
systemctl enable fail2ban
systemctl start fail2ban

echo ""
echo "✅ Setup concluído!"
echo ""
echo "Próximos passos:"
echo "  1. Faça logout e login novamente (para ativar o grupo docker)"
echo "  2. Copie a pasta Docker-compose para o servidor:"
echo "       scp -r ./Docker-compose user@SEU_IP:/app"
echo "  3. No servidor, entre na pasta e suba os containers:"
echo "       cd /app/Docker-compose"
echo "       docker compose up -d --build"
echo "  4. Acompanhe os logs:"
echo "       docker compose logs -f"
