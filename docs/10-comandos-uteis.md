# 10 — Comandos úteis

Placeholders entre `< >` são do seu caso. Nada aqui distribui o jogo.

## Inspeção do APK

```sh
python3 tools/inspect_apk.py <seu-apk>.apk
python3 tools/inspect_apk.py <seu-apk>.apk --symbols 20
python3 tools/inspect_apk.py <seu-apk>.apk --json > inspecao.json

unzip -l <seu-apk>.apk | grep -E 'lib/|assets/' | head
readelf -h <lib>.so | grep -E 'Class|Machine|Type'
readelf -d <lib>.so | grep NEEDED
readelf --dyn-syms <lib>.so | awk '$7=="UND"' | wc -l
nm -D <lib>.so | grep -iE 'JNI_OnLoad|nativeController|MediaPlayer|BGMManager'
strings <lib>.so | grep -iE 'ControllerCodeToName|doMediaPlayer|QueuePlay'
```

## Build e conferência do loader

```sh
zig cc -target aarch64-linux-gnu.2.17 -O2 -o loader <fontes>.c -lm -ldl -lpthread
readelf -V loader | grep GLIBC        # esperado: so 2.17
readelf -d loader | grep NEEDED
file loader
md5sum loader; sha256sum loader
```

## Teste no Termux (proot Debian)

```sh
SDL_VIDEODRIVER=offscreen ALSOFT_DRIVERS=null ./loader gamedata \
  --no-intro --frames 600 --width 640 --height 480 --selftest-input
```

Procurar no log: `0 unresolved`, `JNI_OnLoad`,
`frame N rendered`, `milestone ... OK`, saída 0.
`--headless` puro sem contexto GL não é o modo de teste visual.

## Log do aparelho (leitura rápida)

```sh
grep -E 'nativeControllerState|CONNECTED|analog lx=|phys .* -> engine' port.log
grep -E '^\[bgm\] (open|play|pause|close|volume)|alcOpenDevice' port.log
grep -E 'YUKIBITS AUDIO|ALSOFT|PipeWire|pulse' port.log
grep -E 'frame [0-9]+ rendered|milestone|signal|quitting' port.log
unzip -l pacote.zip        # conferencia do zip (doc 08)
```

## Áudio — diagnóstico rápido

```sh
cat /proc/asound/cards
ALSOFT_DRIVERS=alsa ALSOFT_LOGLEVEL=3 <lancamento do jogo>
# no log: procurar YUKIBITS AUDIO, [ALSOFT], alcOpenDevice, dmix/ALSA lib
```

## Acesso ao console pela rede local (Samba)

Com o Samba do CFW ligado e o console na mesma rede:

```sh
smbclient -L //<IP> -N
smbclient //<IP>/<share> -U '<usuario>%<senha>' \
  -c 'cd roms/ports/<slug>; ls; get <log-do-pacote> -'
smbclient //<IP>/<share> -U '<usuario>%<senha>' \
  -c 'cd roms/ports/<slug>; put <loader-local> <loader>'
```

Depois de cada `put`, baixe o arquivo de volta e compare o hash.
(Sem credenciais reais neste repositório — use as do seu aparelho.)

## Hashes

```sh
md5sum <arquivo>
sha256sum <arquivo>
unzip -l <pacote>.zip
```
