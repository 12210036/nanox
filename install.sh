#!/usr/bin/env bash
set -e

# ==============================================================================
# SCRIPT TRYHARD DE INSTALACIÓN Y DESPLIEGUE PARA NANOX (X11 WM + LEMONBAR)
# ==============================================================================

VERDE="\033[1;32m"
AZUL="\033[1;34m"
ROJO="\033[1;31m"
AMARILLO="\033[1;33m"
RESET="\033[0m"

echo -e "${AZUL}[*] Actualizando sistema e instalando dependencias base (git, compilador, X11, herramientas de compilación)...${RESET}"

if command -v xbps-install &> /dev/null; then
    sudo xbps-install -Syu || true
    sudo xbps-install -y libX11-devel git base-devel libXft-devel freetype-devel
elif command -v pacman &> /dev/null; then
    sudo pacman -Syu --noconfirm
    sudo pacman -S --needed --noconfirm libx11 base-devel git libxft freetype2
elif command -v apt &> /dev/null; then
    sudo apt update
    sudo apt install -y libx11-dev build-essential git libxft-dev libfreetype-dev
fi

# ==============================================================================
# INSTALACIÓN ROBUSTA DE LEMONBAR-XFT DESDE CÓDIGO FUENTE
# ==============================================================================
echo -e "${AZUL}[*] Instalando/Actualizando lemonbar-xft desde repositorio oficial...${RESET}"
TMP_DIR=$(mktemp -d)
git clone https://github.com/KryptosLogic/lemonbar-xft.git "$TMP_DIR/lemonbar-xft"
cd "$TMP_DIR/lemonbar-xft"
make clean || true
make -j$(nproc)
sudo make install
cd - > /dev/null
rm -rf "$TMP_DIR"
echo -e "${VERDE}[+] lemonbar-xft instalado con éxito.${RESET}"

echo -e "${AZUL}[*] Iniciando compilación de nanoX (Window Manager)...${RESET}"

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"

mkdir -p "$BIN_DIR"
cd "$SRC_DIR"

echo -e "${AZUL}[*] Compilando minix (Window Manager)...${RESET}"
g++ main.cpp -o minix -lX11 -O3

echo -e "${AZUL}[*] Moviendo binarios y scripts a $BIN_DIR...${RESET}"
cp minix "$BIN_DIR/nanox-wm"
if [ -f "barra.sh" ]; then
    cp barra.sh "$BIN_DIR/nanox-bar.sh"
    chmod +x "$BIN_DIR/nanox-bar.sh"
fi

chmod +x "$BIN_DIR/nanox-wm"

echo -e "${VERDE}[+] =======================================================${RESET}"
echo -e "${VERDE}[+] ¡Instalación y despliegue tryhard completados con éxito!${RESET}"
echo -e "${VERDE}[+] =======================================================${RESET}"
echo -e "${AZUL}Tus binarios están en:${RESET} $BIN_DIR"
echo -e "    - nanox-wm"
echo -e "    - nanox-bar.sh"
echo -e ""
echo -e "${AMARILLO}Recuerda configurar tu ~/.xinitrc para iniciar nanox-wm con:${RESET}"
echo -e "    exec dbus-run-session $BIN_DIR/nanox-wm"
