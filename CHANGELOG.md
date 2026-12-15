# Histórico do loader de referência

Registro das mudanças do loader usado no port de referência que
originou esta documentação. Hashes completos no doc 15.
As correções v2–v4 são cumulativas sobre o mesmo binário (ver
`tools/reference-loader/`); os launchers de áudio são v5–v8.

## v4 — última versão que roda no aparelho de referência

- Nome de gamepad anunciado ajustado para conter a substring que a
  engine-classifier reconhece como Xbox (`box 360 pad`).
  A versão anterior anunciava um nome que não casava substring nenhuma
  e continuava “genérico” na engine.
- Mantém: menu nos dois eixos, música de faixa inteira, saída
  Start+Select, log limpo.

## v3

- Loader passa a anunciar identidade de gamepad Xbox no caminho SDL
  (antes anunciava o nome real do portátil, classificado como genérico).

## v2

- Menu: D-pad cima/baixo passa a sintetizar o eixo Y (`ly`), além do
  `lx` que já existia. Sem isso, aparelho sem analógico não navega
  na vertical.
- Música: o buffer de áudio do BGM enfileira a faixa inteira
  (antes só ~4 s, depois silêncio). Limite: sem loop automático no fim.

## v1 — primeiro build provado em hardware

- Loader Bionic/JNI AArch64, SDL2/GLES2, OpenAL do sistema,
  entrada SDL/evdev, intro, mapeador de botões, watchdog de saída.
- Menu ainda pulava itens (botão+eixo juntos) e a vertical dependia do
  caminho de botão — corrigido no pacote pelo `input-map.txt`
  (`up/down/left/right = -1`) e no binário pela síntese de `ly`.

## Launchers de áudio (sem trocar o binário)

- Tentativa apenas por ambiente (`ALSOFT_DRIVERS`): insuficiente no
  ArkOS porque o ambiente do sistema já trazia preset e o Pulse não
  tem servidor na sessão do port.
- Versão atual: se não há socket PipeWire, força ALSA com dmix via
  `ALSA_CONFIG_PATH` gerado na hora (placa detectada) e registra
  `YUKIBITS AUDIO: ...` no log. **Pendente de confirmação no R36S.**

## O que ainda falta validar

- Música (BGM) no R36S/ArkOS com o launcher dmix — falta log do aparelho.
- Desempenho: corrida a ~30 fps no H700; nenhuma otimização aplicada
  ainda (nenhuma resolução alterada no build de referência).
- Qualquer outro título ou outra versão de APK da mesma família.
