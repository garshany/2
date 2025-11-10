#!/bin/bash

# ============================================================================
# БЫСТРАЯ УСТАНОВКА ИНСТРУМЕНТОВ ДЛЯ АУДИТА БЕЗОПАСНОСТИ
# ============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}============================================================================${NC}"
echo -e "${BLUE}  🔧 УСТАНОВКА ИНСТРУМЕНТОВ ДЛЯ АУДИТА БЕЗОПАСНОСТИ${NC}"
echo -e "${BLUE}============================================================================${NC}"
echo ""

# Проверка root
if [ "$EUID" -ne 0 ]; then
    echo -e "${YELLOW}⚠️  Скрипт требует root привилегий. Используйте sudo.${NC}"
    echo -e "${YELLOW}   Запустите: sudo $0${NC}"
    exit 1
fi

# Определение ОС
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$NAME
    VER=$VERSION_ID
else
    echo -e "${RED}❌ Не удалось определить ОС${NC}"
    exit 1
fi

echo -e "${GREEN}✓${NC} Обнаружена ОС: $OS $VER"
echo ""

# Обновление системы
echo -e "${BLUE}[1/4] Обновление списка пакетов...${NC}"
if [[ "$OS" == *"Ubuntu"* ]] || [[ "$OS" == *"Debian"* ]]; then
    apt-get update -qq
    echo -e "${GREEN}✓${NC} Система обновлена"
elif [[ "$OS" == *"CentOS"* ]] || [[ "$OS" == *"Red Hat"* ]]; then
    yum update -y -q
    echo -e "${GREEN}✓${NC} Система обновлена"
fi
echo ""

# Установка основных инструментов
echo -e "${BLUE}[2/4] Установка основных инструментов безопасности...${NC}"

if [[ "$OS" == *"Ubuntu"* ]] || [[ "$OS" == *"Debian"* ]]; then
    TOOLS=(
        "nmap"
        "nikto"
        "dirb"
        "gobuster"
        "sqlmap"
        "curl"
        "wget"
        "git"
        "python3"
        "python3-pip"
        "dnsutils"
        "netcat"
        "net-tools"
        "hydra"
        "john"
        "whois"
    )

    for tool in "${TOOLS[@]}"; do
        echo -n "  Устанавливаем $tool... "
        if apt-get install -y -qq $tool > /dev/null 2>&1; then
            echo -e "${GREEN}✓${NC}"
        else
            echo -e "${YELLOW}⚠${NC} (возможно уже установлен)"
        fi
    done

elif [[ "$OS" == *"CentOS"* ]] || [[ "$OS" == *"Red Hat"* ]]; then
    yum install -y -q nmap nikto curl wget git python3 python3-pip bind-utils nc
fi

echo ""

# Установка Python инструментов
echo -e "${BLUE}[3/4] Установка Python инструментов...${NC}"

pip3 install --upgrade pip -q 2>/dev/null || true

PY_TOOLS=(
    "requests"
    "beautifulsoup4"
    "colorama"
    "tqdm"
)

for tool in "${PY_TOOLS[@]}"; do
    echo -n "  Устанавливаем $tool... "
    if pip3 install -q $tool > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC}"
    else
        echo -e "${YELLOW}⚠${NC}"
    fi
done

echo ""

# Установка дополнительных инструментов
echo -e "${BLUE}[4/4] Установка дополнительных инструментов...${NC}"

# testssl.sh
echo -n "  Устанавливаем testssl.sh... "
if [ ! -d "/opt/testssl.sh" ]; then
    git clone -q https://github.com/drwetter/testssl.sh.git /opt/testssl.sh 2>/dev/null
    chmod +x /opt/testssl.sh/testssl.sh
    ln -sf /opt/testssl.sh/testssl.sh /usr/local/bin/testssl 2>/dev/null || true
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${YELLOW}⚠${NC} (уже установлен)"
fi

echo ""

# Проверка установки
echo -e "${BLUE}============================================================================${NC}"
echo -e "${BLUE}  ✅ ПРОВЕРКА УСТАНОВЛЕННЫХ ИНСТРУМЕНТОВ${NC}"
echo -e "${BLUE}============================================================================${NC}"
echo ""

check_tool() {
    if command -v $1 &> /dev/null; then
        version=$($1 --version 2>/dev/null | head -1 || echo "")
        echo -e "${GREEN}✓${NC} $1 - ${version:-установлен}"
    else
        echo -e "${RED}✗${NC} $1 - НЕ НАЙДЕН"
    fi
}

check_tool "nmap"
check_tool "nikto"
check_tool "dirb"
check_tool "gobuster"
check_tool "sqlmap"
check_tool "curl"
check_tool "wget"
check_tool "dig"
check_tool "python3"
check_tool "testssl"

echo ""
echo -e "${BLUE}============================================================================${NC}"
echo -e "${GREEN}  🎉 УСТАНОВКА ЗАВЕРШЕНА!${NC}"
echo -e "${BLUE}============================================================================${NC}"
echo ""
echo -e "${YELLOW}📚 Примеры использования:${NC}"
echo ""
echo -e "  ${GREEN}nmap${NC} -sV -sC tftorg.ru"
echo -e "  ${GREEN}nikto${NC} -h http://tftorg.ru"
echo -e "  ${GREEN}gobuster${NC} dir -u http://tftorg.ru -w /usr/share/dirb/wordlists/common.txt"
echo -e "  ${GREEN}sqlmap${NC} -u 'http://tftorg.ru/api?id=1'"
echo -e "  ${GREEN}testssl${NC} https://tftorg.ru"
echo ""
echo -e "${YELLOW}📖 Полная документация:${NC} /home/user/2/SETUP_SECURITY_TOOLS.md"
echo ""
echo -e "${RED}⚠️  ВАЖНО:${NC} Используйте эти инструменты только на своих сайтах!"
echo ""
