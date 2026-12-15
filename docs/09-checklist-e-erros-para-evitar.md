# 09 — Checklist e erros para evitar

## Antes de codar

- [ ] APK inspecionado (`tools/inspect_apk.py` + leitura manual de JNI/`.so`).
- [ ] Veredito GO / GO-COM-RESSALVAS / NO-GO anotado, com o motivo.
- [ ] Tabela de controles retirada **desta** `.so`, não de outro título.
- [ ] Música mapeada por módulo (quem chama `QueuePlay` e com qual faixa).

## Build

- [ ] Alvo `aarch64-linux-gnu.2.17`; `readelf -V` só com `GLIBC_2.17`.
- [ ] `readelf -d`: NEEDED enxuto; SDL/GLES/OpenAL por `dlopen`.
- [ ] Nenhum caminho absoluto da máquina de build dentro do comportamento
      esperado em runtime (endereço de save/assets é relativo a `gamedata/`).

## Entrada

- [ ] Menu anda nos **dois eixos** em aparelho sem analógico (`lx` **e** `ly`).
- [ ] Um caminho só por direção: botão **ou** eixo, nunca os dois.
- [ ] Nome de gamepad anunciado casa uma substring da tabela da engine.
- [ ] `input-calibrated.txt` **fora** do zip; mapeador roda na 1ª abertura.
- [ ] Start/Select conferidos por tela (menu, seleção, corrida) no log.

## Áudio

- [ ] BGM enfileira a faixa inteira ou faz streaming com refill.
- [ ] SFX e BGM testados **separados** (um toca ≠ o outro toca).
- [ ] No ArkOS, log tem a linha de decisão de áudio do launcher.
- [ ] Loop/retomada tratados como limitação conhecida até provar o contrário.

## Pacote

- [ ] Zip sem `.apk`, sem `.so` do jogo, sem `assets/`, sem saves, sem logs.
- [ ] `port.json` com `porter` somente a assinatura pública combinada.
- [ ] Um único zip “atual” na pasta de entrega; antigos em `_nao-testar-antiga/`.
- [ ] Descompacta em `ports/` sem pasta aninhada; `.sh` na raiz sobrescrito.
- [ ] Hash do zip registrado (doc 15) e árvore conferida com `unzip -l`.

## Erros que já custaram caro (não repetir)

1. **Menu travado na vertical** — sintetizar só `lx` e esquecer `ly`.
2. **Menu pulando item** — botão D-pad + eixo juntos no mesmo aperto.
3. **Música de ~4 s** — decodificar a faixa e enfileirar só os primeiros
   buffers.
4. **“Xbox” que a engine não reconhece** — nome anunciado sem nenhuma
   substring da tabela dela.
5. **Correção de launcher que não pega** — atualizar só a pasta do jogo
   e deixar o `.sh` antigo na raiz de `ports/` (ou ambiente presetado
   vencer um `:-` ingênuo).
6. **Dois zips parecidos** na mesma pasta: o teste roda no velho e o
   diagnóstico persegue fantasma. Um zip atual, resto arquivado.
7. **Perseguir defeito inexistente:** tela sem música que também é
   muda no original não é bug do port — confira por módulo/referência.
