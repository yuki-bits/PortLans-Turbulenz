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


# --- Audio/BGM (YUKI BITS v11) ---
# Ordem: (1) PipeWire; (2) ~/.asoundrc do usuario com dmix LEGIVEL (usa
# como esta, sem sobrescrever); (3) dmix gerado so com placa REAL
# detectada em /proc/asound/cards e validada em /dev/snd/controlC<n>;
# (4) padrao do sistema (sem ALSA_CONFIG_PATH). Nunca config com placa
# chutada/copiada: hw invalido => contexto nulo => flood de alGetError.
# Log verboso desligado por padrao (mesmo motivo).
export ALSOFT_LOGLEVEL=0
AUDIO_MODE=""
CARD=""
if [ -S "${PIPEWIRE_RUNTIME_DIR:-/none}/pipewire-0" ] || [ -S "${XDG_RUNTIME_DIR:-/run/user/1000}/pipewire-0" ] || ls /run/user/*/pipewire-0 >/dev/null 2>&1; then
  export ALSOFT_DRIVERS="pipewire,pulse,alsa"
  AUDIO_MODE="pipewire path"
elif [ -r "$HOME/.asoundrc" ] && grep -q "dmix" "$HOME/.asoundrc" 2>/dev/null; then
  unset ALSA_CONFIG_PATH
  rm -f .asound.conf
  export ALSOFT_DRIVERS="alsa"
  AUDIO_MODE="user-asoundrc dmix ($HOME/.asoundrc)"
else
  if [ -r /proc/asound/cards ]; then
    CARD=$(sed -n 's/^ *\([0-9][0-9]*\) \[.*rk817.*/\1/p' /proc/asound/cards | head -1)
    [ -z "$CARD" ] && CARD=$(sed -n 's/^ *\([0-9][0-9]*\) \[.*es8388.*/\1/p' /proc/asound/cards | head -1)
    [ -z "$CARD" ] && CARD=$(grep -v -i hdmi /proc/asound/cards | sed -n 's/^ *\([0-9][0-9]*\) .*/\1/p' | head -1)
    [ -n "$CARD" ] && [ ! -e "/dev/snd/controlC$CARD" ] && CARD=""
  fi
  if [ -n "$CARD" ]; then
    {
      echo 'pcm.!default {'
      echo '        type plug'
      echo '        slave.pcm "dmix0"'
      echo '}'
      echo 'pcm.dmix0  {'
      echo ' type dmix'
      echo ' ipc_key 1024'
      echo ' slave {'
      echo '  pcm "hw:'$CARD',0"'
      echo '  period_time 0'
      echo '  period_size 1024'
      echo '  buffer_size 4096'
      echo '  rate 44100'
      echo ' }'
      echo 'bindings {'
      echo ' 0 0'
      echo ' 1 1'
      echo ' }'
      echo '}'
      echo 'ctl.!default { type hw card '$CARD' }'
    } > .asound.conf 2>/dev/null && export ALSA_CONFIG_PATH="$PWD/.asound.conf"
    export ALSOFT_DRIVERS="alsa"
    AUDIO_MODE="generated dmix CARD=$CARD ALSA_CONFIG_PATH=$ALSA_CONFIG_PATH"
  else
    unset ALSA_CONFIG_PATH
    rm -f .asound.conf
    export ALSOFT_DRIVERS="alsa"
    AUDIO_MODE="system-default (sem dmix proprio validado)"
  fi
fi
{
  echo "YUKIBITS AUDIO: $AUDIO_MODE ALSOFT_DRIVERS=$ALSOFT_DRIVERS HOME=$HOME CARD=${CARD:-none}"
  echo "--- /proc/asound/cards ---"
  cat /proc/asound/cards 2>/dev/null
  echo "--- /dev/snd ---"
  ls /dev/snd 2>/dev/null
} >> marco3.log

./finalfreeway2r gamedata >> marco3.log 2>&1
