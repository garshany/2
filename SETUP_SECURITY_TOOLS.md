# 🛠️ ПОЛНАЯ УСТАНОВКА ИНСТРУМЕНТОВ ДЛЯ АУДИТА БЕЗОПАСНОСТИ

## 📦 СПИСОК НЕОБХОДИМЫХ ИНСТРУМЕНТОВ

### Основные инструменты сканирования:
1. **nmap** - сканер портов и сетевой разведки
2. **nikto** - сканер веб-уязвимостей
3. **dirb/dirbuster** - поиск скрытых директорий
4. **gobuster** - быстрый поиск директорий и DNS
5. **sqlmap** - автоматический поиск SQL injection
6. **wpscan** - сканер WordPress (если используется)
7. **nuclei** - современный сканер уязвимостей
8. **testssl.sh** - проверка SSL/TLS конфигурации
9. **wafw00f** - определение WAF (Web Application Firewall)
10. **whatweb** - определение технологий сайта

---

## 🐧 УСТАНОВКА НА LINUX (Ubuntu/Debian)

### Способ 1: Через APT (Рекомендуется)

```bash
# Обновляем список пакетов
sudo apt-get update

# Устанавливаем основные инструменты
sudo apt-get install -y \
    nmap \
    nikto \
    dirb \
    gobuster \
    sqlmap \
    wafw00f \
    whatweb \
    curl \
    wget \
    git \
    python3 \
    python3-pip \
    dnsutils \
    netcat \
    hydra \
    john \
    hashcat \
    metasploit-framework

# Проверяем установку
nmap --version
nikto -Version
gobuster version
sqlmap --version
```

### Способ 2: Установка дополнительных инструментов вручную

```bash
# testssl.sh
cd /opt
sudo git clone https://github.com/drwetter/testssl.sh.git
cd testssl.sh
sudo chmod +x testssl.sh
sudo ln -s /opt/testssl.sh/testssl.sh /usr/local/bin/testssl

# nuclei
GO111MODULE=on go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
# или
wget https://github.com/projectdiscovery/nuclei/releases/download/v3.1.0/nuclei_3.1.0_linux_amd64.zip
unzip nuclei_3.1.0_linux_amd64.zip
sudo mv nuclei /usr/local/bin/
nuclei -version

# ffuf (Fast web fuzzer)
go install github.com/ffuf/ffuf/v2@latest
# или
wget https://github.com/ffuf/ffuf/releases/download/v2.1.0/ffuf_2.1.0_linux_amd64.tar.gz
tar -xzf ffuf_2.1.0_linux_amd64.tar.gz
sudo mv ffuf /usr/local/bin/
```

### Способ 3: Python инструменты

```bash
# Обновляем pip
pip3 install --upgrade pip

# Устанавливаем Python инструменты
pip3 install \
    requests \
    beautifulsoup4 \
    lxml \
    selenium \
    scrapy \
    paramiko \
    pycryptodome \
    python-nmap \
    colorama \
    tqdm

# Дополнительные инструменты
pip3 install arjun          # Находит скрытые параметры API
pip3 install sublist3r      # Поиск поддоменов
pip3 install xsstrike       # XSS сканер
```

---

## 🍎 УСТАНОВКА НА MACOS

```bash
# Устанавливаем Homebrew (если еще не установлен)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Устанавливаем инструменты
brew install nmap
brew install nikto
brew install dirb
brew install gobuster
brew install sqlmap
brew install john
brew install hydra
brew install wget
brew install git

# testssl.sh
git clone https://github.com/drwetter/testssl.sh.git
cd testssl.sh
chmod +x testssl.sh
```

---

## 🪟 УСТАНОВКА НА WINDOWS

### Вариант 1: WSL (Windows Subsystem for Linux) - Рекомендуется

```powershell
# Установка WSL2
wsl --install

# После установки запустите Ubuntu и выполните команды для Linux выше
```

### Вариант 2: Native Windows

```powershell
# Установка через Chocolatey
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://chocolatey.org/install.ps1'))

# Установка инструментов
choco install nmap -y
choco install wireshark -y
choco install python3 -y
choco install git -y

# Скачайте вручную:
# - Nikto: https://github.com/sullo/nikto
# - Burp Suite: https://portswigger.net/burp/communitydownload
# - OWASP ZAP: https://www.zaproxy.org/download/
```

---

## 🐳 DOCKER (Самый простой способ)

```bash
# Используйте готовый образ Kali Linux с предустановленными инструментами
docker pull kalilinux/kali-rolling

# Запуск контейнера
docker run -it --rm kalilinux/kali-rolling /bin/bash

# Внутри контейнера обновите и установите инструменты
apt-get update
apt-get install -y kali-linux-default
```

---

## 🔧 ПРОВЕРКА УСТАНОВКИ

Создайте скрипт для проверки:

```bash
#!/bin/bash

echo "Проверка установленных инструментов:"
echo "===================================="

tools=(
    "nmap"
    "nikto"
    "dirb"
    "gobuster"
    "sqlmap"
    "curl"
    "wget"
    "dig"
    "netcat"
    "python3"
)

for tool in "${tools[@]}"; do
    if command -v $tool &> /dev/null; then
        version=$(eval "$tool --version 2>/dev/null | head -1" || echo "installed")
        echo "✅ $tool - $version"
    else
        echo "❌ $tool - НЕ УСТАНОВЛЕН"
    fi
done
```

---

## 📚 ИСПОЛЬЗОВАНИЕ ИНСТРУМЕНТОВ

### 1. NMAP - Сканирование портов

```bash
# Базовое сканирование
nmap tftorg.ru

# Полное сканирование всех портов
nmap -p- tftorg.ru

# Определение версий и ОС
nmap -sV -O tftorg.ru

# Агрессивное сканирование
nmap -A -T4 tftorg.ru

# Поиск уязвимостей с NSE скриптами
nmap --script vuln tftorg.ru

# Сканирование конкретных портов
nmap -p 80,443,8080,8443 tftorg.ru
```

### 2. NIKTO - Сканирование веб-уязвимостей

```bash
# Базовое сканирование
nikto -h http://tftorg.ru

# С указанием порта
nikto -h https://tftorg.ru:443

# Полное сканирование
nikto -h http://tftorg.ru -Tuning x

# Сохранение результатов
nikto -h http://tftorg.ru -o nikto_results.html -Format html
```

### 3. GOBUSTER - Поиск директорий

```bash
# Поиск директорий
gobuster dir -u http://tftorg.ru -w /usr/share/wordlists/dirb/common.txt

# С указанием расширений файлов
gobuster dir -u http://tftorg.ru -w wordlist.txt -x php,html,js,txt

# Поиск поддоменов
gobuster dns -d tftorg.ru -w /usr/share/wordlists/subdomains.txt

# Игнорирование определенных статусов
gobuster dir -u http://tftorg.ru -w wordlist.txt -b 404,403
```

### 4. SQLMAP - Поиск SQL Injection

```bash
# Тестирование конкретного URL
sqlmap -u "http://tftorg.ru/apirest/ozonlink/add" --data="email=test@mail.ru&city=1"

# Полное сканирование
sqlmap -u "http://tftorg.ru/page.php?id=1" --batch --dbs

# Извлечение данных из БД
sqlmap -u "http://tftorg.ru/page.php?id=1" -D database_name --tables
sqlmap -u "http://tftorg.ru/page.php?id=1" -D database_name -T users --dump

# POST запросы
sqlmap -u "http://tftorg.ru/api" --data="param=value" --method POST
```

### 5. TESTSSL - Проверка SSL/TLS

```bash
# Полная проверка SSL
testssl https://tftorg.ru

# Проверка конкретных уязвимостей
testssl --heartbleed --ccs-injection --poodle https://tftorg.ru

# Проверка протоколов
testssl --protocols https://tftorg.ru

# Сохранение в файл
testssl --html https://tftorg.ru > ssl_report.html
```

### 6. WAFW00F - Определение WAF

```bash
# Проверка наличия WAF
wafw00f https://tftorg.ru

# Детальный вывод
wafw00f -v https://tftorg.ru
```

### 7. WHATWEB - Определение технологий

```bash
# Базовая проверка
whatweb https://tftorg.ru

# Агрессивное сканирование
whatweb -a 3 https://tftorg.ru

# С verbose выводом
whatweb -v https://tftorg.ru
```

---

## 🚀 БЫСТРЫЙ СТАРТ - ПОЛНЫЙ АУДИТ

Создайте скрипт для автоматического аудита:

```bash
#!/bin/bash

TARGET="tftorg.ru"
OUTPUT_DIR="audit_results_$(date +%Y%m%d_%H%M%S)"
mkdir -p $OUTPUT_DIR

echo "🔥 Начинаем полный аудит $TARGET"
echo "📁 Результаты будут сохранены в: $OUTPUT_DIR"

# 1. Nmap сканирование
echo "[1/8] Nmap сканирование портов..."
nmap -sV -sC -oA "$OUTPUT_DIR/nmap" $TARGET

# 2. Nikto
echo "[2/8] Nikto веб-сканирование..."
nikto -h http://$TARGET -o "$OUTPUT_DIR/nikto.html" -Format html

# 3. WhatWeb
echo "[3/8] WhatWeb определение технологий..."
whatweb -v http://$TARGET > "$OUTPUT_DIR/whatweb.txt"

# 4. WAFW00F
echo "[4/8] Проверка WAF..."
wafw00f http://$TARGET > "$OUTPUT_DIR/wafw00f.txt"

# 5. SSL Test
echo "[5/8] Тестирование SSL/TLS..."
testssl --html http://$TARGET > "$OUTPUT_DIR/testssl.html"

# 6. Gobuster
echo "[6/8] Поиск директорий..."
gobuster dir -u http://$TARGET -w /usr/share/dirb/wordlists/common.txt -o "$OUTPUT_DIR/gobuster.txt"

# 7. Sublist3r (поиск поддоменов)
echo "[7/8] Поиск поддоменов..."
sublist3r -d $TARGET -o "$OUTPUT_DIR/subdomains.txt"

# 8. Custom scripts
echo "[8/8] Запуск кастомных проверок..."
curl -I http://$TARGET > "$OUTPUT_DIR/headers.txt"

echo "✅ Аудит завершен! Результаты в: $OUTPUT_DIR"
```

Сохраните как `full_audit.sh` и запустите:
```bash
chmod +x full_audit.sh
./full_audit.sh
```

---

## ⚠️ ВАЖНЫЕ ЗАМЕЧАНИЯ

1. **Легальность**: Проводите тесты ТОЛЬКО на своих сайтах или с письменного разрешения владельца
2. **Rate Limiting**: Используйте флаги `-t` для ограничения скорости сканирования
3. **Логи**: Все тесты оставляют следы в логах сервера
4. **Ответственность**: Вы несете ответственность за свои действия

---

## 🎓 ОБУЧАЮЩИЕ РЕСУРСЫ

- **OWASP Testing Guide**: https://owasp.org/www-project-web-security-testing-guide/
- **HackTheBox**: https://www.hackthebox.com/
- **TryHackMe**: https://tryhackme.com/
- **PortSwigger Academy**: https://portswigger.net/web-security
- **PentesterLab**: https://pentesterlab.com/

---

## 📞 ПОДДЕРЖКА

- Nmap: https://nmap.org/book/man.html
- Nikto: https://github.com/sullo/nikto/wiki
- SQLMap: https://github.com/sqlmapproject/sqlmap/wiki
- OWASP ZAP: https://www.zaproxy.org/docs/

---

**Удачного тестирования! 🚀**
