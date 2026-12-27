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


# --- Audio/BGM (YUKI BITS v10): usa o dmix do dono; config propria so
# validada. Nunca ALSA_CONFIG_PATH com placa chutada (hw:0 invalido =>
# contexto nulo => flood alGetError). Ordem:
# 1) PipeWire (socket) -> pipewire
# 2) ~/.asoundrc do usuario com dmix legivel -> alsa (usa como esta)
# 3) ~/.asoundrcfords/.asoundrcbak com dmix -> copia p/ config local
# 4) nenhum dmix legivel -> null (jogo roda mudo, sem flood)
export ALSOFT_LOGLEVEL="${ALSOFT_LOGLEVEL:-0}"
AUDIO_MODE=""
if [ -S "${PIPEWIRE_RUNTIME_DIR:-/none}/pipewire-0" ] || [ -S "${XDG_RUNTIME_DIR:-/run/user/1000}/pipewire-0" ] || ls /run/user/*/pipewire-0 >/dev/null 2>&1; then
  export ALSOFT_DRIVERS="pipewire,pulse,alsa"
  AUDIO_MODE="pipewire path"
elif [ -r "$HOME/.asoundrc" ] && grep -q "dmix" "$HOME/.asoundrc" 2>/dev/null; then
  export ALSOFT_DRIVERS="alsa"
  AUDIO_MODE="user-asoundrc dmix ($HOME/.asoundrc)"
else
  SRC_CFG=""
  for f in "$HOME/.asoundrcfords" "$HOME/.asoundrcbak" "$HOME/.asoundrc"; do
    if [ -r "$f" ] && grep -q "dmix" "$f" 2>/dev/null; then SRC_CFG="$f"; break; fi
  done
  if [ -n "$SRC_CFG" ]; then
    cp "$SRC_CFG" .asound.conf 2>/dev/null && export ALSA_CONFIG_PATH="$PWD/.asound.conf"
    export ALSOFT_DRIVERS="alsa"
    AUDIO_MODE="copied dmix from $SRC_CFG ALSA_CONFIG_PATH=$ALSA_CONFIG_PATH"
  else
    export ALSOFT_DRIVERS="null"
    AUDIO_MODE="null (sem dmix legivel; jogo roda sem travar)"
  fi
fi
echo "YUKIBITS AUDIO: $AUDIO_MODE ALSOFT_DRIVERS=$ALSOFT_DRIVERS HOME=$HOME" >> marco3.log

./finalfreeway2r gamedata >> marco3.log 2>&1
