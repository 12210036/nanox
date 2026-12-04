#!/usr/bin/env bash
set -e

# ==============================================================================
# SCRIPT TRYHARD DE INSTALACIÓN Y DESPLIEGUE PARA NANOX (X11 WM + RAYLIB RUNNER)
# ==============================================================================

VERDE="\033[1;32m"
AZUL="\033[1;34m"
ROJO="\033[1;31m"
AMARILLO="\033[1;33m"
RESET="\033[0m"

echo -e "${AZUL}[*] Detectando gestor de paquetes del sistema...${RESET}"

# Detectar distribución y instalar dependencias automáticamente
if command -v xbps-install &> /dev/null; then
    echo -e "${AMARILLO}[+] Sistema basado en Void Linux detectado.${RESET}"
    sudo xbps-install -Syu
    sudo xbps-install -y libX11-devel raylib-devel git base-devel
elif command -v pacman &> /dev/null; then
    echo -e "${AMARILLO}[+] Sistema basado en Arch Linux detectado.${RESET}"
    sudo pacman -Syu --noconfirm
    sudo pacman -S --needed --noconfirm libx11 raylib base-devel git
elif command -v apt &> /dev/null; then
    echo -e "${AMARILLO}[+] Sistema basado en Debian/Ubuntu detectado.${RESET}"
    sudo apt update
    sudo apt install -y libx11-dev libraylib-dev build-essential git
else
    echo -e "${ROJO}[!] No se pudo detectar un gestor de paquetes compatible automáticamente (Void, Arch, Debian/Ubuntu).${RESET}"
    echo -e "${ROJO}[!] Asegúrate de instalar manualmente: libX11-devel, raylib-devel (o equivalentes) y un compilador de C++.${RESET}"
fi

# Instalar lemonbar-xft si no está instalado
if ! command -v lemonbar &> /dev/null; then
    echo -e "${AZUL}[*] lemonbar no encontrado. Instalando lemonbar-xft...${RESET}"
    TMP_DIR=$(mktemp -d)
    git clone https://github.com/KryptosLogic/lemonbar-xft.git "$TMP_DIR/lemonbar-xft"
    cd "$TMP_DIR/lemonbar-xft"
    make
    sudo make install
    cd - > /dev/null
    rm -rf "$TMP_DIR"
else
    echo -e "${VERDE}[+] lemonbar ya está instalado.${RESET}"
fi

echo -e "${AZUL}[*] Iniciando compilación de nanoX...${RESET}"

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"

# Crear directorio local de binarios directamente usando comando normal dentro del home permitido
mkdir -p "$BIN_DIR"

cd "$SRC_DIR"

echo -e "${AZUL}[*] Compilando minix (Window Manager)...${RESET}"
g++ main.cpp -o minix -lX11 -O3

echo -e "${AZUL}[*] Compilando runner (Lanzador de aplicaciones con Raylib)...${RESET}"
g++ runner.cpp -o runner -lraylib -lGL -lm -lpthread -ldl -lrt -lX11 -O3

echo -e "${AZUL}[*] Moviendo binarios y scripts a $BIN_DIR...${RESET}"
cp minix "$BIN_DIR/nanox-wm"
cp runner "$BIN_DIR/nanox-runner"
if [ -f "barra.sh" ]; then
    cp barra.sh "$BIN_DIR/nanox-bar.sh"
    chmod +x "$BIN_DIR/nanox-bar.sh"
fi

chmod +x "$BIN_DIR/nanox-wm"
chmod +x "$BIN_DIR/nanox-runner"

echo -e "${VERDE}[+] =======================================================${RESET}"
echo -e "${VERDE}[+] ¡Instalación y despliegue tryhard completados con éxito!${RESET}"
echo -e "${VERDE}[+] =======================================================${RESET}"
echo -e "${AZUL}Tus binarios están en:${RESET} $BIN_DIR"
echo -e "    - nanox-wm"
echo -e "    - nanox-runner"
echo -e "    - nanox-bar.sh"
echo -e ""
echo -e "${AMARILLO}Recuerda configurar tu ~/.xinitrc para iniciar nanox-wm con:${RESET}"
echo -e "    exec dbus-run-session $BIN_DIR/nanox-wm"
