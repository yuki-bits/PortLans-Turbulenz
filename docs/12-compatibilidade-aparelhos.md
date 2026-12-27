# 12 — Compatibilidade por aparelho

Resumo operacional em [COMPATIBILIDADE.md](../COMPATIBILIDADE.md).
Aqui ficam os detalhes por combinação aparelho × subsistema.

## Anbernic RG35XX Plus (H700) / Knulli — confirmado

- Vídeo SDL2/GLES do firmware em 640×480.
- Entrada evdev+SDL; D-pad mapeado como eixos `lx/ly` com a correção
  de botão duplicado do doc 05.
- Áudio: PipeWire do firmware atende engine e BGM. Menu principal sem
  música por desenho do jogo; corrida com faixa inteira audível.
- Cadência medida no log: menu/seleção ~16,7–18 ms, corrida ~33 ms.

## R36S / ArkOS e dArkOS — parcialmente confirmado

- Jogo abre, roda menus/corrida, gamepad reconhecido pelo nome
  anunciado, saída limpa. Desempenho de vídeo na mesma ordem
  (corrida ~30 fps nos trechos amostrados).
- **SFX normal; BGM bloqueada** por `alcOpenDevice failed` em todas as
  tentativas, com o MP3 decodificando certo. Causa lida do log:
  segunda abertura de dispositivo negada sem PipeWire/Pulse úteis.
- Sessões 1–3 tocaram; sessão 4 falhou 9× com `Device or resource busy`. Correção dmix no launcher pronta e revisada quanto à detecção da
  placa (`rk817`), **aguardando o log do aparelho** com a linha
  `YUKIBITS AUDIO: alsa/dmix ...` seguida de música audível.
  Até lá: trate como “preparado”, não como “funciona no R36S”.

## Termux + proot Debian — bancada, não é aparelho-alvo

- Offscreen llvmpipe valida loader/JNI/loop/SFX-mudo de teste.
- Não valida cor final, latência de entrada física, mixagem de áudio
  do CFW nem desempenho do Mali real. Serve para cortar hipóteses
  baratas antes de gastar um round de hardware.

## Outros aparelhos/CFWs

Nenhuma afirmação. O que muda entre eles: nome do controle evdev/SDL,
existência de PipeWire/Pulse/dmix, placa de áudio e ordem de cards,
driver Mali e inventário de libs do sistema (`dlopen` no log conta).
Se o seu caso não está na matriz, ele entra como **não testado** —
preencha com log, não com otimismo.

## Como reportar (resumo)

Template **Relato de compatibilidade** do repo. Anexe trechos do log
com: decisão de áudio do launcher, tipo de gamepad, eventos
`phys/analog`, `[bgm] open/play`, erros `ALSOFT/ALSA` e cadência de
frames. Sem APK, sem assets extraídos, sem dados pessoais/IPs.
