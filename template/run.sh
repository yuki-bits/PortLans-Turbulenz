#!/bin/sh
# <Titulo do jogo> - port YUKI BITS (preencha os 4 nomes abaixo)
# Estrutura instalada em ports/:
#   <Titulo>.sh                       <- este launcher (menu)
#   <Titulo> - Mapear Botoes.sh       <- launcher do mapeador
#   <slug>/                           <- pasta do jogo
#     <loader>                        <- binario do loader/adaptador
#     input-map.txt
#     gamedata/                       <- APK do jogador aqui dentro

GAME_DIR="game"          # pasta do jogo ao lado deste .sh
LOADER_BIN="loader"      # binario do loader (mesmo nome da pasta se quiser)
GAME_LIB="libgame.so"    # .so principal esperada dentro do APK (adaptador)
LOG_FILE="port.log"

cd "$(dirname "$0")/$GAME_DIR" || exit 1
chmod +x "./$LOADER_BIN" 2>/dev/null

if [ ! -f "gamedata/lib/arm64-v8a/$GAME_LIB" ] || [ ! -d gamedata/assets ]; then
  APK="$(ls gamedata/*.apk ../*.apk 2>/dev/null | head -1)"
  if [ -z "$APK" ]; then
    echo "ERRO: coloque o APK em $GAME_DIR/gamedata/" > "$LOG_FILE"
    exit 1
  fi
  case "$APK" in /*) ;; *) APK="$PWD/$APK" ;; esac
  echo "Extraindo libs + assets do APK..." > "$LOG_FILE"
  (cd gamedata && unzip -o "$APK" 'lib/arm64-v8a/*' 'assets/*' >> "../$LOG_FILE" 2>&1) || \
  (cd gamedata && python3 -c "import zipfile,sys; z=zipfile.ZipFile(sys.argv[1]); [z.extract(n) for n in z.namelist() if n.startswith('lib/arm64-v8a/') or n.startswith('assets/')]" "$APK" >> "../$LOG_FILE" 2>&1)
fi

# Audio (OpenAL Soft): PipeWire onde houver; senao ALSA via dmix.
# Ver docs/07-audio-por-sistema.md deste repositorio.
export ALSOFT_LOGLEVEL="${ALSOFT_LOGLEVEL:-3}"
if [ -S "${PIPEWIRE_RUNTIME_DIR:-/none}/pipewire-0" ] || [ -S "${XDG_RUNTIME_DIR:-/run/user/1000}/pipewire-0" ] || ls /run/user/*/pipewire-0 >/dev/null 2>&1; then
  export ALSOFT_DRIVERS="pipewire,pulse,alsa"
  echo "YUKIBITS AUDIO: pipewire path" >> "$LOG_FILE"
else
  export ALSOFT_DRIVERS="alsa"
  CARD=0
  if [ -r /proc/asound/cards ]; then
    c=$(sed -n 's/^ *\([0-9][0-9]*\) \[rk817[ ]*\].*/\1/p' /proc/asound/cards | head -1)
    [ -z "$c" ] && c=$(sed -n 's/^ *\([0-9][0-9]*\) \[.*$/\1/p' /proc/asound/cards | head -1)
    [ -n "$c" ] && CARD=$c
  fi
  {
    echo 'pcm.!default { type plug; slave.pcm "dmix0" }'
    echo 'pcm.dmix0 { type dmix; ipc_key 1024; slave { pcm "hw:'$CARD',0"; period_time 0; period_size 1024; buffer_size 4096; rate 48000 } }'
    echo 'ctl.!default { type hw; card '$CARD' }'
  } > .asound.conf 2>/dev/null && export ALSA_CONFIG_PATH="$PWD/.asound.conf"
  echo "YUKIBITS AUDIO: alsa/dmix CARD=$CARD ALSA_CONFIG_PATH=$ALSA_CONFIG_PATH" >> "$LOG_FILE"
fi

./"$LOADER_BIN" gamedata >> "$LOG_FILE" 2>&1
