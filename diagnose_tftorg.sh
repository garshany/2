#!/bin/bash

# Скрипт диагностики для tftorg.ru
# Автоматическая проверка состояния сайта

echo "=================================================="
echo "   ДИАГНОСТИКА САЙТА tftorg.ru"
echo "=================================================="
echo ""

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

SITE="tftorg.ru"

echo "🔍 1. Проверка DNS резолюции..."
if host $SITE > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} DNS работает"
    host $SITE
else
    echo -e "${RED}✗${NC} DNS не резолвится"
fi
echo ""

echo "🌐 2. Проверка HTTP доступности..."
HTTP_STATUS=$(curl -o /dev/null -s -w "%{http_code}" --max-time 5 http://$SITE 2>/dev/null)
if [ "$HTTP_STATUS" -eq 301 ] || [ "$HTTP_STATUS" -eq 200 ]; then
    echo -e "${GREEN}✓${NC} HTTP доступен (код: $HTTP_STATUS)"
else
    echo -e "${RED}✗${NC} HTTP недоступен (код: $HTTP_STATUS)"
fi
echo ""

echo "🔒 3. Проверка HTTPS доступности..."
HTTPS_STATUS=$(curl -o /dev/null -s -w "%{http_code}" --max-time 5 https://$SITE 2>/dev/null)
if [ "$HTTPS_STATUS" -eq 200 ]; then
    echo -e "${GREEN}✓${NC} HTTPS работает (код: $HTTPS_STATUS)"
elif [ "$HTTPS_STATUS" -eq 503 ]; then
    echo -e "${RED}✗${NC} HTTPS возвращает 503 Service Unavailable"
else
    echo -e "${YELLOW}⚠${NC} HTTPS возвращает код: $HTTPS_STATUS"
fi
echo ""

echo "🔐 4. Проверка SSL сертификата..."
if echo | openssl s_client -connect $SITE:443 -servername $SITE 2>/dev/null | grep -q "Verify return code: 0"; then
    echo -e "${GREEN}✓${NC} SSL сертификат валиден"
else
    echo -e "${YELLOW}⚠${NC} Проблемы с SSL сертификатом"
fi
echo ""

echo "📋 5. Проверка HTTP заголовков..."
echo "Получение заголовков..."
curl -I --max-time 5 http://$SITE 2>&1 | grep -iE "server|x-|content-security|strict-transport|x-frame"
echo ""

echo "🛡️ 6. Проверка заголовков безопасности..."
HEADERS=$(curl -I -s --max-time 5 https://$SITE 2>&1)

check_header() {
    if echo "$HEADERS" | grep -qi "$1"; then
        echo -e "${GREEN}✓${NC} $1"
    else
        echo -e "${RED}✗${NC} $1 отсутствует"
    fi
}

check_header "Strict-Transport-Security"
check_header "X-Frame-Options"
check_header "X-Content-Type-Options"
check_header "Content-Security-Policy"
check_header "X-XSS-Protection"
echo ""

echo "🌍 7. Проверка поддоменов..."
for subdomain in www api admin test dev staging; do
    STATUS=$(curl -o /dev/null -s -w "%{http_code}" --max-time 3 http://${subdomain}.${SITE} 2>/dev/null)
    if [ "$STATUS" -eq 200 ] || [ "$STATUS" -eq 301 ]; then
        echo -e "${GREEN}✓${NC} ${subdomain}.${SITE} - код: $STATUS"
    elif [ "$STATUS" -eq 503 ]; then
        echo -e "${RED}✗${NC} ${subdomain}.${SITE} - 503 Unavailable"
    else
        echo -e "${YELLOW}⚠${NC} ${subdomain}.${SITE} - код: $STATUS"
    fi
done
echo ""

echo "📊 8. Информация о сервере..."
SERVER_INFO=$(curl -I -s --max-time 5 http://$SITE 2>&1 | grep -i "server:" | head -1)
echo "Сервер: $SERVER_INFO"
echo ""

echo "=================================================="
echo "   ДИАГНОСТИКА ЗАВЕРШЕНА"
echo "=================================================="
echo ""
echo "💡 РЕКОМЕНДАЦИИ:"
echo "   1. Если сайт возвращает 503 - проверьте backend сервер"
echo "   2. Проверьте логи nginx: tail -f /var/log/nginx/error.log"
echo "   3. Проверьте статус nginx: systemctl status nginx"
echo "   4. Проверьте конфигурацию: nginx -t"
echo ""
