# 03 — Ambiente e build do loader

## Ambiente de desenvolvimento

| Ferramenta | Uso |
|---|---|
| Termux + `proot-distro` (Debian) | bancada de teste sem aparelho |
| `zig cc` | cross-compile ARM64 → glibc antiga |
| `readelf` / `nm` / `strings` / `objdump` | inspeção de `.so` e do loader |
| Python 3 (stdlib) | inspetor de APK, empacotamento, patches |
| qemu-aarch64 (opcional) | conferência rápida de binários |

No aparelho, o jogo roda direto no Linux do CFW (Knulli/ArkOS),
sem AndroidRuntime e sem X11.

## Compilação (padrão do build de referência)

```sh
zig cc -target aarch64-linux-gnu.2.17 -O2 -o loader \
  main.c loader.c shims.c jni_shim.c video.c input.c \
  intro.c mapper.c loading.c bgm.c glibc_compat.c adaptador.c \
  -lm -ldl -lpthread
```

Arquivos acima são os do **build de referência** (vistos no DWARF do
binário). O núcleo C completo desse build não é redistribuído neste
repositório (doc 16); para outro jogo, monte o seu `adaptador.c` sobre
um núcleo equivalente e ajuste a lista de arquivos ao seu projeto.

## Conferências obrigatórias antes de empacotar

```sh
readelf -h loader | grep -E 'Machine|Type'
readelf -d loader | grep NEEDED
readelf -V loader | grep GLIBC
```

Esperado no padrão de referência:

- `Machine: AArch64`
- `NEEDED` enxuto: `libc.so.6`, `libpthread.so.0`, `libdl.so.2`
  (SDL2/GLES/OpenAL entram por `dlopen` em runtime, não por NEEDED)
- Versões GLIBC **somente 2.17** — qualquer símbolo maior quebra em
  CFW com glibc antiga. Se aparecer, volte o alvo/flags, não o CFW.

## Bibliotecas do sistema em runtime

O loader procura no sistema, nesta ordem de espírito (doc 04/07):

- vídeo: SDL2 + EGL/GLES (`libSDL2`, `libEGL`, `libGLESv2`);
- áudio: OpenAL Soft do sistema (`libopenal.so.1`);
- compactação/áudio utilitário conforme o adaptador (`libz`, `libm`).

Se um `dlopen` falhar, o log mostra a linha `[host] dlopen ...` —
comece o diagnóstico por aí, não pela tela do jogo.

## Teste headless no Termux

```sh
SDL_VIDEODRIVER=offscreen ALSOFT_DRIVERS=null ./loader gamedata \
  --no-intro --frames 600 --width 640 --height 480 --selftest-input
```

Esperado: libs mapeadas com `0 unresolved`, `JNI_OnLoad` OK,
`milestone 3 OK` e saída 0. `--headless` puro (sem contexto GL) cai
na inicialização gráfica da `.so` — limitação do modo, não do port.

## O que não fazer

- Compilar nativo no Termux: nasce binário Android/Bionic, que não
  roda no Linux do portátil.
- Subir o alvo glibc para “resolver” erro de símbolo sem medir o
  estrago: você troca um erro de log por tela preta no CFW antigo.
- Misturar o núcleo de outra engine (outro adaptador) achando que é
  intercambiável: só o núcleo genérico se reaproveita, o adaptador é por jogo.
