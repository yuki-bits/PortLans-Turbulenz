#!/bin/sh
# Final Freeway 2R - port Yuki Bits (loader Bionic/JNI, sem emulador)
# Estrutura na pasta ports:
#   Final Freeway 2R.sh          <- este launcher (aparece no menu)
#   finalfreeway2r/finalfreeway2r
#   finalfreeway2r/input-map.txt
#   finalfreeway2r/gamedata/     <- coloque o APK do jogo aqui
cd "$(dirname "$0")/finalfreeway2r" || exit 1
chmod +x ./finalfreeway2r 2>/dev/null

if [ ! -f gamedata/lib/arm64-v8a/libtherun2.so ] || [ ! -d gamedata/assets ]; then
  APK="$(ls gamedata/*.apk ../*.apk 2>/dev/null | head -1)"
  if [ -z "$APK" ]; then
    echo "ERRO: coloque o APK do Final Freeway 2R em finalfreeway2r/gamedata/" > marco3.log
    exit 1
  fi
  case "$APK" in /*) ;; *) APK="$PWD/$APK" ;; esac
  echo "Extraindo libs + assets do APK..." > marco3.log
  (cd gamedata && unzip -o "$APK" 'lib/arm64-v8a/*' 'assets/*' >> ../marco3.log 2>&1) || \
  (cd gamedata && python3 -c "import zipfile,sys; z=zipfile.ZipFile(sys.argv[1]); [z.extract(n) for n in z.namelist() if n.startswith('lib/arm64-v8a/') or n.startswith('assets/')]" "$APK" >> ../marco3.log 2>&1)
fi


# --- Audio/BGM (YUKI BITS v9): nao sobrescreve o ~/.asoundrc do dono ---
# Ordem: (1) PipeWire presente -> pipewire; (2) ~/.asoundrc do usuario com
# dmix -> usa como esta (ALSOFT so o ALSA); (3) sem nada -> dmix proprio
# por-usuario. A linha "YUKIBITS AUDIO:" no log diz qual caminho rodou.
export ALSOFT_LOGLEVEL="${ALSOFT_LOGLEVEL:-3}"
AUDIO_MODE=""
if [ -S "${PIPEWIRE_RUNTIME_DIR:-/none}/pipewire-0" ] || [ -S "${XDG_RUNTIME_DIR:-/run/user/1000}/pipewire-0" ] || ls /run/user/*/pipewire-0 >/dev/null 2>&1; then
  export ALSOFT_DRIVERS="pipewire,pulse,alsa"
  AUDIO_MODE="pipewire path"
elif [ -r "$HOME/.asoundrc" ] && grep -q "dmix" "$HOME/.asoundrc" 2>/dev/null; then
  export ALSOFT_DRIVERS="alsa"
  AUDIO_MODE="user-asoundrc dmix ($HOME/.asoundrc)"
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
    echo 'pcm.dmix0 { type dmix; ipc_key 1024; slave { pcm "hw:'$CARD',0"; period_time 0; period_size 1024; buffer_size 4096; rate 44100 } }'
    echo 'ctl.!default { type hw; card '$CARD' }'
  } > .asound.conf 2>/dev/null && export ALSA_CONFIG_PATH="$PWD/.asound.conf"
  AUDIO_MODE="alsa/dmix CARD=$CARD ALSA_CONFIG_PATH=$ALSA_CONFIG_PATH"
fi
echo "YUKIBITS AUDIO: $AUDIO_MODE ALSOFT_DRIVERS=$ALSOFT_DRIVERS HOME=$HOME" >> marco3.log

./finalfreeway2r gamedata >> marco3.log 2>&1
