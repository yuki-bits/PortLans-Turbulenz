# Patch do loader de referência

`patch-reference-loader.py` transforma o binário do loader na versão
original provada em hardware (`v1`, md5
`f55de51993fe8546cdb3980efe0bfa56`) no loader final usado no aparelho
de referência (`v4`, md5 `cd3b840bc24280fa2451606123feae7e`).

## O que ele corrige (os padrões, não só os endereços)

1. **Menu vertical em aparelho sem analógico** — a rotina que recalcula
   os eixos passa a sintetizar o eixo vertical (`ly`) do D-pad cima/baixo
   além do `lx`
   que já existia. No build de referência o bloco reusado foi o de
   `start_select_axes` (desligado por padrão).
2. **Música que some em ~4 s** — o toque de BGM enfileira a faixa
   inteira no OpenAL em vez de 4 pedaços de ~1 s.
3. **Identidade do gamepad** — o nome anunciado ao jogo passa a ser um
   nome que a engine classifica como Xbox (substring `box 360 pad`),
   em vez do nome real do portátil.

## Limites honestos

- Os endereços foram tirados da **disassembly daquele build específico**
  do loader. Outro build (outro adaptador, outra otimização) muda tudo:
  **não aplique cego** — localize as rotinas equivalentes
  (`recompute_axes`, o loop de buffers do BGM, o anúncio no caminho SDL)
  com `objdump -d`/`nm` e adapte.
- O patch é sobre **nosso** loader, nunca sobre a `.so` do jogo.
- Nenhum binário vai neste repositório. O script serve como registro
  reproduzível do que foi mudado e por quê; os docs 05–07 explicam
  cada correção sem depender dele.
