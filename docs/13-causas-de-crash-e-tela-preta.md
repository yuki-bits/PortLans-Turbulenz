# 13 — Causas de crash, tela preta, sem som e menu estranho

Sintoma → causa provável → correção → confirmação no log.
Uma hipótese por vez, sempre.

## Não abre / volta ao menu de Ports

| Causa provável | Correção | Confirmação |
|---|---|---|
| APK fora de `gamedata/` ou zip aninhado | reinstalar pela árvore do doc 08 | log sem `ERRO: coloque o APK...` |
| lib extraída não é a esperada (APK split/versão trocada) | um único APK arm64 com a lib do adaptador | `inspecionar` (doc 02) + libs mapeadas no log |
| `GLIBC_2.xx not found` | recompilar no alvo 2.17 (doc 03) | `readelf -V` só 2.17 |
| launcher da raiz de `ports/` não atualizado | sobrescrever o `.sh` ao atualizar | linha `YUKIBITS AUDIO:` no log |

## Tela preta ou crash visual

| Causa provável | Correção | Confirmação |
|---|---|---|
| Teste `--headless` sem contexto GL (só bancada) | usar offscreen com llvmpipe | `milestone OK` no Termux |
| contexto/apresentação errada no CFW | conferir `dlopen` de EGL/GLES e o modo SDL do firmware | linhas `[host] dlopen ... ok` + frames renderizando |
| Imagem distorcida numa região | viewport/matriz/UV — uma hipótese por log/screenshot | comparativo antes/depois, assets intocados |

## Controles

| Sintoma | Causa provável | Correção |
|---|---|---|
| Menu não anda pra cima/baixo | só `lx` sintetizado; `ly` sempre 0 | síntese dos dois eixos (doc 05) |
| Menu **pula** uma opção por aperto | botão D-pad + eixo juntos | um caminho só; `up/down/left/right = -1` se o menu anda pelo eixo |
| Personagem/seleção pula de 2 em 2 | mesmo defeito acima, horizontal | idem com `left/right = -1` |
| Start/Select trocados | fonte SDL×evdev cruzada | `input_source` forçado por log, ou `swap_start_select=1` |
| Botão físico certo, código errado | mapa físico de outro aparelho | recalibrar no mapeador; não distribuir calibragem alheia |
| Engine mostra controle genérico | nome anunciado sem substring da tabela | anunciar nome que case (doc 05) e conferir `CONNECTED ('<nome>')` |

## Áudio e música

| Sintoma | Causa provável | Correção |
|---|---|---|
| Música toca ~4 s e some | só os primeiros buffers enfileirados | faixa inteira ou streaming com refill (doc 06) |
| Menu sem música, resto toca | pode ser o desenho do jogo | conferir no original e nos chamadores por módulo (doc 06) |
| Volume `0.00` repetido no log | fade do gerenciador, não arquivo faltando | cruzar com `open/play` da faixa seguinte |
| SFX toca, música muda (`alcOpenDevice failed`) | 2ª abertura de dispositivo negada (ArkOS) | launcher dmix do doc 07; exigir linha `YUKIBITS AUDIO:` |
| Tudo mudo, inclusive SFX | sistema/driver de áudio | doc 07 passo 4 — não é o BGM |
| Música não reinicia ao fim da faixa | limite conhecido do loader atual | tratar como trabalho novo (refill/loop), doc 06 |

## Sinais de log que encerram a discussão

- `0 unresolved` + `JNI_OnLoad` OK: o mapeamento ELF/JNI está são.
- `milestone ... OK` + desligamento ordenado: loop fechou sem crash.
- `[main] signal 11` com backtrace: ler o endereço dos frames contra
  o binário usado naquele teste (hash do doc 15) antes de teorizar.
- Frames em ~33 ms só na corrida: gargalo de render naquela tela,
  não “incompatibilidade geral”.
