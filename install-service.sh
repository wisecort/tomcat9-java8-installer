#!/bin/bash
# =============================================================
# Script de Instalação do Tomcat 9
# Uso: ./.install-service
# =============================================================

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo ""
echo "============================================="
echo "   Instalação do Apache Tomcat 9 + Java 8   "
echo "============================================="
echo ""
echo "  Versões incluídas neste pacote:"
echo "  - Apache Tomcat : 9.0.115"
echo "  - Java (JDK)    : 1.8.0_202 (Java 8)"
echo "  - Driver MSSQL  : mssql-jdbc-13.2.0.jre8"
echo "============================================="
echo ""

# -------------------------------------------------------------
# 1. Solicitar nome do Tomcat
# -------------------------------------------------------------
echo "  Exemplos de nome: tomcat9, tomcat, tomcat-sistema"
echo ""
read -p "Digite o nome para esta instância do Tomcat: " TOMCAT_NAME

if [[ -z "$TOMCAT_NAME" ]]; then
  echo -e "${RED}[ERRO] Nome não pode ser vazio.${NC}"
  exit 1
fi

INSTALL_DIR="/opt/${TOMCAT_NAME}"
SERVICE_FILE="/etc/systemd/system/${TOMCAT_NAME}.service"

# -------------------------------------------------------------
# 2. Verificar se pasta já existe
# -------------------------------------------------------------
if [ -d "$INSTALL_DIR" ]; then
  echo -e "${RED}[ERRO] A pasta ${INSTALL_DIR} já existe!${NC}"
  echo -e "${YELLOW}       Escolha outro nome para evitar sobrescrever uma instalação existente.${NC}"
  exit 1
fi

# -------------------------------------------------------------
# 3. Verificar se serviço já existe
# -------------------------------------------------------------
if [ -f "$SERVICE_FILE" ]; then
  echo -e "${RED}[ERRO] O serviço ${TOMCAT_NAME}.service já existe em /etc/systemd/system/!${NC}"
  echo -e "${YELLOW}       Escolha outro nome para evitar conflito com serviço existente.${NC}"
  exit 1
fi

# -------------------------------------------------------------
# 4. Confirmar instalação
# -------------------------------------------------------------
echo ""
echo -e "${YELLOW}Resumo da instalação:${NC}"
echo "  Nome da instância : ${TOMCAT_NAME}"
echo "  Diretório         : ${INSTALL_DIR}"
echo "  Serviço systemd   : ${TOMCAT_NAME}.service"
echo ""
read -p "Confirma a instalação? (s/n): " CONFIRM

if [[ "$CONFIRM" != "s" && "$CONFIRM" != "S" ]]; then
  echo -e "${YELLOW}Instalação cancelada.${NC}"
  exit 0
fi

# -------------------------------------------------------------
# 5. Verificar usuário tomcat
# -------------------------------------------------------------
echo ""
echo "[1/5] Verificando usuário tomcat..."
if ! id "tomcat" &>/dev/null; then
  echo "      Usuário tomcat não encontrado. Criando..."
  useradd -r -m -U -d /opt/tomcat -s /bin/false tomcat
  echo -e "      ${GREEN}Usuário tomcat criado.${NC}"
else
  echo -e "      ${GREEN}Usuário tomcat já existe.${NC}"
fi

# -------------------------------------------------------------
# 6. Copiar arquivos
# -------------------------------------------------------------
echo "[2/5] Copiando arquivos para ${INSTALL_DIR}..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cp -r "$SCRIPT_DIR" "$INSTALL_DIR"
echo -e "      ${GREEN}Arquivos copiados.${NC}"

# -------------------------------------------------------------
# 7. Ajustar permissões
# -------------------------------------------------------------
echo "[3/5] Ajustando permissões..."
chown -R tomcat:tomcat "$INSTALL_DIR"
find "$INSTALL_DIR" -type d -exec chmod 755 {} \;
find "$INSTALL_DIR" -type f -exec chmod 644 {} \;
chmod +x "$INSTALL_DIR"/bin/*.sh
chmod +x "$INSTALL_DIR"/jdk1.8.0_202/bin/*
chmod +x "$INSTALL_DIR"/jdk1.8.0_202/jre/bin/*
chmod 750 "$INSTALL_DIR"/logs
chmod 750 "$INSTALL_DIR"/temp
chmod 750 "$INSTALL_DIR"/work
chmod 750 "$INSTALL_DIR"/webapps
echo -e "      ${GREEN}Permissões ajustadas.${NC}"

# -------------------------------------------------------------
# 8. Criar arquivo de serviço systemd
# -------------------------------------------------------------
echo "[4/5] Criando serviço ${TOMCAT_NAME}.service..."
cat > "$SERVICE_FILE" << EOF
[Unit]
Description=Tomcat 9 - ${TOMCAT_NAME}
After=network.target

[Service]
Type=forking
User=tomcat
Group=tomcat
Environment="JAVA_HOME=${INSTALL_DIR}/jdk1.8.0_202/jre"
Environment="JAVA_OPTS=-Dfile.encoding=ISO-8859-1 -Duser.language=pt -Duser.region=BR -Djava.awt.headless=true -Djava.security.egd=file:///dev/urandom"
Environment="WEBRUN_HOME=${INSTALL_DIR}/settings"
Environment="CATALINA_BASE=${INSTALL_DIR}"
Environment="CATALINA_HOME=${INSTALL_DIR}"
Environment="CATALINA_PID=${INSTALL_DIR}/temp/tomcat.pid"
Environment="CATALINA_OPTS=-Xms4096M -Xmx7168M -XX:NewSize=256m -XX:MaxNewSize=4096m -XX:MetaspaceSize=256m -XX:MaxMetaspaceSize=512m -XX:+DisableExplicitGC"
ExecStart=${INSTALL_DIR}/bin/startup.sh
ExecStop=/bin/kill -15 \$MAINPID
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

echo -e "      ${GREEN}Serviço criado em ${SERVICE_FILE}.${NC}"

# -------------------------------------------------------------
# 9. Habilitar e iniciar serviço
# -------------------------------------------------------------
echo "[5/5] Habilitando e iniciando o serviço..."
systemctl daemon-reload
systemctl enable "${TOMCAT_NAME}.service"
systemctl start "${TOMCAT_NAME}.service"

sleep 3

if systemctl is-active --quiet "${TOMCAT_NAME}.service"; then
  echo -e "      ${GREEN}Serviço ${TOMCAT_NAME} iniciado com sucesso!${NC}"
else
  echo -e "      ${RED}Serviço falhou ao iniciar. Verifique com:${NC}"
  echo "      journalctl -xeu ${TOMCAT_NAME}.service"
  echo "      cat ${INSTALL_DIR}/logs/catalina.out"
  exit 1
fi

# -------------------------------------------------------------
# Conclusão
# -------------------------------------------------------------
echo ""
echo "============================================="
echo -e "${GREEN}   Instalação concluída com sucesso!${NC}"
echo "============================================="
echo ""
echo "  Instância  : ${TOMCAT_NAME}"
echo "  Diretório  : ${INSTALL_DIR}"
echo "  Serviço    : systemctl status ${TOMCAT_NAME}"
echo "  Logs       : ${INSTALL_DIR}/logs/catalina.out"
echo ""
