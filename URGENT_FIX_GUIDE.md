# 🚨 СРОЧНАЯ ИНСТРУКЦИЯ ПО ВОССТАНОВЛЕНИЮ tftorg.ru

## ⚠️ КРИТИЧЕСКАЯ СИТУАЦИЯ
Сайт **полностью недоступен** (503 Service Unavailable)

---

## ✅ НЕМЕДЛЕННЫЕ ДЕЙСТВИЯ (5 минут)

### Шаг 1: Подключитесь к серверу
```bash
ssh root@your-server-ip
# или
ssh user@tftorg.ru
```

### Шаг 2: Проверьте статус nginx
```bash
systemctl status nginx
```

**Если nginx не запущен:**
```bash
systemctl start nginx
systemctl enable nginx  # автозапуск при перезагрузке
```

**Если nginx запущен, перезапустите:**
```bash
systemctl restart nginx
```

### Шаг 3: Проверьте логи
```bash
# Проверьте ошибки nginx
tail -100 /var/log/nginx/error.log

# Проверьте access логи
tail -100 /var/log/nginx/access.log

# Если используется envoy
journalctl -u envoy -n 100
```

### Шаг 4: Проверьте конфигурацию nginx
```bash
nginx -t
```

**Если есть ошибки - исправьте их и перезапустите:**
```bash
nginx -t
systemctl restart nginx
```

### Шаг 5: Проверьте доступность сайта
```bash
curl -I http://localhost
curl -I https://localhost
curl -I http://tftorg.ru
```

---

## 🔧 ИСПРАВЛЕНИЕ TLS ПРОБЛЕМ

### Проблема: TLS_error:|268436526:SSL routines:OPENSSL_internal:TLSV1_ALERT_PROTOCOL_VERSION

Это означает несовместимость версий TLS между envoy и nginx.

### Решение:

**1. Откройте конфигурацию nginx:**
```bash
nano /etc/nginx/nginx.conf
# или
nano /etc/nginx/sites-enabled/tftorg.ru
```

**2. Добавьте/измените TLS настройки:**
```nginx
server {
    listen 443 ssl http2;
    server_name tftorg.ru www.tftorg.ru;

    # TLS протоколы
    ssl_protocols TLSv1.2 TLSv1.3;

    # Cipher suites
    ssl_ciphers 'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384';

    ssl_prefer_server_ciphers off;

    # Путь к сертификатам
    ssl_certificate /path/to/your/cert.pem;
    ssl_certificate_key /path/to/your/key.pem;

    # ... остальная конфигурация
}
```

**3. Проверьте и перезапустите:**
```bash
nginx -t
systemctl restart nginx
```

---

## 🔒 ПРОВЕРКА SSL СЕРТИФИКАТОВ

### Проверьте валидность сертификатов:
```bash
# Проверка срока действия
openssl x509 -in /path/to/cert.pem -noout -dates

# Проверка содержимого сертификата
openssl x509 -in /path/to/cert.pem -noout -text

# Проверка приватного ключа
openssl rsa -in /path/to/key.pem -check
```

### Если сертификат истек или отсутствует:

**Используйте Let's Encrypt (рекомендуется):**
```bash
# Установка certbot
apt-get install certbot python3-certbot-nginx

# Получение сертификата
certbot --nginx -d tftorg.ru -d www.tftorg.ru

# Проверка автообновления
certbot renew --dry-run
```

---

## 🛡️ ДОБАВЛЕНИЕ ЗАГОЛОВКОВ БЕЗОПАСНОСТИ

После восстановления работы сайта:

**1. Откройте конфигурацию:**
```bash
nano /etc/nginx/nginx.conf
```

**2. Добавьте в блок server {}:**
```nginx
# Заголовки безопасности
add_header Strict-Transport-Security "max-age=31536000; includeSubDomains; preload" always;
add_header X-Frame-Options "SAMEORIGIN" always;
add_header X-Content-Type-Options "nosniff" always;
add_header X-XSS-Protection "1; mode=block" always;
add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline';" always;
add_header Referrer-Policy "strict-origin-when-cross-origin" always;

# Скрыть версию nginx
server_tokens off;
```

**3. Перезапустите:**
```bash
nginx -t && systemctl reload nginx
```

---

## 🔍 ДИАГНОСТИКА

### Используйте прилагаемый скрипт:
```bash
./diagnose_tftorg.sh
```

### Или вручную:
```bash
# Проверка портов
netstat -tlnp | grep nginx
ss -tlnp | grep nginx

# Проверка процессов
ps aux | grep nginx

# Проверка файрвола
ufw status
iptables -L

# Проверка SELinux (если используется)
sestatus
```

---

## 📋 CHECKLIST ВОССТАНОВЛЕНИЯ

- [ ] Подключился к серверу
- [ ] Проверил статус nginx (`systemctl status nginx`)
- [ ] Проверил логи (`tail -f /var/log/nginx/error.log`)
- [ ] Проверил конфигурацию (`nginx -t`)
- [ ] Перезапустил nginx (`systemctl restart nginx`)
- [ ] Проверил SSL сертификаты
- [ ] Исправил TLS настройки
- [ ] Проверил доступность сайта (`curl -I http://tftorg.ru`)
- [ ] Добавил заголовки безопасности
- [ ] Скрыл версию nginx (`server_tokens off;`)
- [ ] Настроил мониторинг

---

## 🆘 ЕСЛИ НИЧЕГО НЕ ПОМОГАЕТ

### Проверьте envoy proxy:
```bash
# Статус envoy
systemctl status envoy

# Логи envoy
journalctl -u envoy -f

# Конфигурация envoy
cat /etc/envoy/envoy.yaml
```

### Проверьте upstream конфигурацию в envoy:
- Правильный ли IP/порт backend сервера?
- Настроен ли health check?
- Правильная ли TLS конфигурация?

### Временное решение - отключите TLS между envoy и nginx:
В конфигурации envoy измените upstream на HTTP вместо HTTPS (временно!):
```yaml
clusters:
  - name: backend
    connect_timeout: 5s
    type: STRICT_DNS
    lb_policy: ROUND_ROBIN
    load_assignment:
      cluster_name: backend
      endpoints:
      - lb_endpoints:
        - endpoint:
            address:
              socket_address:
                address: 127.0.0.1
                port_value: 8080  # HTTP порт nginx
```

---

## 📞 КОНТАКТЫ ДЛЯ ПОМОЩИ

- Проверьте документацию nginx: https://nginx.org/ru/docs/
- Проверьте документацию envoy: https://www.envoyproxy.io/docs
- Community форум nginx: https://forum.nginx.org/

---

## ⏱️ ВРЕМЯ НА ВОССТАНОВЛЕНИЕ

- **Простой случай (nginx не запущен)**: 2-5 минут
- **Средний случай (проблемы с TLS)**: 10-30 минут
- **Сложный случай (envoy + nginx)**: 30-60 минут

---

**УДАЧИ! Сайт должен заработать!** 🚀
