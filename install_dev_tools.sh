#!/bin/bash

set -e  # Завершити скрипт при помилці

echo "=== Початок встановлення інструментів для розробки ==="

# --- Функція перевірки команди ---
check_command() {
    command -v "$1" >/dev/null 2>&1
}

# --- Встановлення Docker ---
if check_command docker; then
    echo "✅ Docker вже встановлений: $(docker --version)"
else
    echo "🚀 Встановлення Docker..."
    sudo apt update -y
    sudo apt install -y ca-certificates curl gnupg lsb-release

    # Додавання офіційного репозиторію Docker
    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
      https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | \
      sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

    sudo apt update -y
    sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

    echo "✅ Docker встановлено успішно."
fi

# --- Встановлення Docker Compose ---
if check_command docker-compose; then
    echo "✅ Docker Compose вже встановлений: $(docker-compose --version)"
else
    echo "🚀 Встановлення Docker Compose..."
    DOCKER_COMPOSE_VERSION="2.20.0"
    sudo curl -L "https://github.com/docker/compose/releases/download/v${DOCKER_COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
    echo "✅ Docker Compose встановлено успішно."
fi

# --- Встановлення Python ---
if check_command python3; then
    PY_VERSION=$(python3 -V 2>&1 | awk '{print $2}')
    PY_MAJOR=$(echo "$PY_VERSION" | cut -d. -f1)
    PY_MINOR=$(echo "$PY_VERSION" | cut -d. -f2)
    if (( PY_MAJOR > 3 || (PY_MAJOR == 3 && PY_MINOR >= 9) )); then
        echo "✅ Python вже встановлений (версія $PY_VERSION)"
    else
        echo "⚙️ Встановлюється новіша версія Python..."
        sudo apt update -y
        sudo apt install -y python3 python3-pip
    fi
else
    echo "🚀 Встановлення Python..."
    sudo apt update -y
    sudo apt install -y python3 python3-pip
    echo "✅ Python встановлено успішно."
fi

# --- Встановлення Django ---
if python3 -m django --version >/dev/null 2>&1; then
    echo "✅ Django вже встановлений: $(python3 -m django --version)"
else
    echo "🚀 Встановлення Django через pip..."
    pip3 install --upgrade pip
    pip3 install django
    echo "✅ Django встановлено успішно: $(python3 -m django --version)"
fi

echo "🎉 Усі необхідні інструменти встановлено!"
