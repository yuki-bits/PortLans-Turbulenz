#!/bin/sh
# <Titulo do jogo> - Mapear Botoes (YUKI BITS)
# So funciona se o loader/adaptador aceitar --map-buttons (confirme com
# `strings <loader> | grep map-buttons` antes de distribuir).
GAME_DIR="game"
LOADER_BIN="loader"
LOG_FILE="port.log"
cd "$(dirname "$0")/$GAME_DIR" || exit 1
chmod +x "./$LOADER_BIN" 2>/dev/null
./"$LOADER_BIN" gamedata --map-buttons >> "$LOG_FILE" 2>&1
