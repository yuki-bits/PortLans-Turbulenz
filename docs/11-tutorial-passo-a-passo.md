# 11 — Tutorial passo a passo

Roteiro completo, na ordem em que foi executado no build de referência.
Não pule etapas: cada uma elimina uma classe inteira de defeito.

## 1. Inspecione o seu APK

```sh
python3 tools/inspect_apk.py <seu-apk>.apk --symbols 20
```

Anote: ABI(s), libs, símbolos indefinidos, marcadores de engine,
tamanho de assets. Extraia a lib principal só para inspeção
(`readelf`/`strings`/`nm`) — nunca para redistribuir.

## 2. Decida GO / GO-COM-RESSALVAS / NO-GO

- Só 32-bit, Unity/Unreal, Java puro sem parte nativa, DRM ou online
  obrigatório → **NO-GO** neste modelo.
- ARM64 nativo com interface JNI mapeável → siga, registrando as
  ressalvas (ex.: faixas longas, aparelho sem analógico).

## 3. Mapeie JNI e controles da `.so` deste jogo

- Métodos nativos no DEX ↔ exports/símbolos na `.so`.
- Tabela nome↔código de botão **desta** lib; papel de Start/Select
  por tela, lido dos handlers.
- Quem chama música em cada módulo (faixa, loop, fade).

## 4. Monte o loader (núcleo + adaptador)

Núcleo: ELF/relocações, shims, despacho JNI, vídeo SDL/GLES, OpenAL,
entrada SDL/evdev, intro/mapeador/carregamento/watchdog.
Adaptador: nomes JNI deste jogo, stubs com valores certos,
identidade de gamepad anunciada, caminhos de `gamedata/`.

## 5. Compile para glibc antiga e confira

```sh
zig cc -target aarch64-linux-gnu.2.17 ...
readelf -V loader | grep GLIBC   # só 2.17
```

## 6. Teste no Termux até o milestone

Offscreen llvmpipe, frames contados, selftest de entrada
(doc 03/10). Critério: `0 unresolved`, `JNI_OnLoad` OK, loop fecha
limpo. Imagem errada aqui ainda é barata de corrigir.

## 7. Treine a entrada num aparelho sem analógico

- Sintetize `lx` **e** `ly` do D-pad; L2/R2 digitais viram freio/gás.
- Escolha **um** caminho por direção (botão ou eixo) — nunca os dois.
- Calibre com o mapeador no aparelho; confira no log
  `phys ... -> engine ...` e `analog lx=... ly=...` por tela.

## 8. Treine o áudio nos dois firmwares

- Knulli: PipeWire abre os dois caminhos de áudio.
- ArkOS: se SFX toca e BGM falha com `alcOpenDevice`, aplique o
  launcher dmix (doc 07) e exija a linha `YUKIBITS AUDIO:` no log.
- Confira faixa por tela: abertura, seleção, corrida, créditos.

## 9. Teste em hardware via log

Envie só o loader/launcher corrigido (pela rede local ou pelo zip),
rode menu + seleção + corrida, saia com Start+Select e leia:

- tipo de controle registrado;
- `lx/ly` por aperto;
- `[bgm] open/play/pause/close` por faixa;
- ms/frame por tela e saída limpa (`milestone ... OK`, sem `signal`).

Uma hipótese por round. Anote o que mudou e o que a evidência mostrou.

## 10. Empacote traga-seu-APK e guarde o resto fora do cartão

Zip do doc 08 + `template/` deste repo como esqueleto. Confira a
listagem (sem APK/assets/libs), registre hash (doc 15) e deixe **um**
zip atual na pasta de entrega. Backup e versões antigas ficam na sua
pasta de projeto no Android — nunca dentro de `ports/`.
