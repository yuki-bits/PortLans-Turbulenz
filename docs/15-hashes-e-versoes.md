# 15 — Hashes e versões do loader de referência

Hashes do **nosso loader** (não do jogo). Servem para saber qual
binário estava no aparelho em cada log — sem o hash do teste, o log
não prova versão nenhuma. Hash do APK/assets de referência não é
publicado aqui (não distribuímos o jogo).

## Binários do loader

| Versão | Mudança principal | MD5 | SHA-256 |
|---|---|---|---|
| v1 | primeiro build provado em hardware | `f55de51993fe8546cdb3980efe0bfa56` | `c39484e71536bdd2d5f868c7c4dfd7989c8646bb107b84c7a0c6f370588de857` |
| v2 | menu com eixo Y sintetizado + faixa inteira no BGM | `14e4132353e022f021128c805b04e241` | `2f58508104c8f3fa1e8984c451f84e1009dca31ae5418cae2a5f7956da66c73e` |
| v3 | anúncio de gamepad em nome Xbox (formato que não casou a tabela) | `0cbbaaf938d257ac3eff0146dd1d9322` | `d58c82709eaf3ba487ba745a6485181e872ead7d1170bbc2f298d464e6434bb9` |
| v4 | nome anunciado corrigido para casar a substring da engine | `cd3b840bc24280fa2451606123feae7e` | `3d9ed64af794e762967b7ea722b7b628487b44dc9adc14b640f19c92682e4e35` |

O patch v1→v4 reproduzível está em
`tools/reference-loader/patch-reference-loader.py` (só vale para o
build exato acima; reconstrua os endereços para qualquer outro build).

## Launchers (sem troca de binário)

| Rodada | O que mudou | Estado |
|---|---|---|
| áudio v1 | nenhuma variável de áudio | Knulli OK; ArkOS com `alcOpenDevice failed` |
| áudio v2 | `ALSOFT_DRIVERS=pipewire,pulse,alsa` + log verboso | ArkOS seguiu falhando (preset/servidor ausente) |
| áudio v3 | força ALSA+dmix por caminho de pasta + detecção de placa | preparação; detecção exercitada fora do aparelho |
| áudio v4 (atual) | decisão pelo socket PipeWire, driver forçado, dmix com placa detectada, linha `YUKIBITS AUDIO:` no log | **pendente de confirmação no R36S** |

## Ambiente das medições citadas

- Aparelho principal: RG35XX Plus / Knulli, tela 640×480.
  Sessão limpa registrada: 2285 frames até a saída, sem crash.
- Aparelho secundário: R36S / ArkOS ou dArkOS, via log enviado.
- Bancada: Termux + proot Debian, llvmpipe 640×480, `milestone 3 OK`.

## Como citar uma versão num relato

Informe versão do loader (tabela acima) **e** a rodada do launcher.
“Mesmo binário, launcher antigo” e “binário novo, launcher velho” são
testes diferentes — o log de áudio (`YUKIBITS AUDIO:`) separa os dois.
