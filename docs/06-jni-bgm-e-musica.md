# 06 — JNI, BGM e música

## Despacho JNI nos dois sentidos

O loader finge a metade Java que a `.so` espera:

- **A engine chama o loader:** atividade/entrada, arquivos e prefs,
  áudio/media-player, capacidades do aparelho. Cada nome de método é
  despachado por string para uma implementação ou stub com retorno
  pensado (não `0` por precaução — stub errado muda comportamento).
- **O loader chama a engine:** a cada frame/evento, entrega estado de
  controle (`Down/Up/Analog`), redimensiona a janela e avança o loop
  de renderização dentro da `.so` mapeada.

Categorias que apareceram no build de referência (nomes exatos variam
por título — extraia do DEX/`.so` do seu):

| Categoria | Exemplos de chamadas | Quem responde |
|---|---|---|
| Ciclo de vida | criação da atividade, init/shutdown de arquivos | engine (chamada pelo loader) |
| Arquivos/prefs | carregar dados, ler/gravar preferências | loader (disco em `gamedata/`) |
| Entrada | config de hardware, estado do controle, botões, eixos analógicos | loader (SDL/evdev) |
| Som | abrir/tocar/pausar/fechar mídia, volume | loader (BGM própria) |
| Capacidades | toque, mouse, teclado, tela/notch, versão do app | loader (stubs com valores do aparelho alvo) |

## Duas vias de áudio (não confunda)

1. **SFX da engine:** a `.so` do jogo tem o player de efeitos sobre a
   `libopenal.so` que acompanha o APK; o loader resolve os símbolos
   para o OpenAL do sistema. Se o efeito toca, esta via abriu o
   dispositivo uma vez.
2. **BGM/música do loader:** quando o jogo pede MediaPlayer
   (`doMediaPlayerOpen/Play/...`), quem toca é a implementação do
   loader (decodifica MP3 com dr_mp3 e enfileira no OpenAL).

Sintoma “efeito toca, música não” quase sempre mora na via 2
(doc 07). Sintoma “tudo mudo” mora no sistema/driver.

## O bug da música que sumia (padrão pra não repetir)

No build inicial, o toque de BGM decodificava a faixa inteira mas
enfileirava só **4 buffers de 22050 amostras (~1 s cada)** e nunca
realimentava a fonte. Resultado medido:

- efeito de abertura de 2,9 s: tocava inteiro (cabe nos 4 buffers);
- faixas de corrida de ~85–107 s: tocavam ~4 s e o silêncio voltava.

Correção do build de referência: enfileirar a faixa inteira num
buffer só. Custo concreto a considerar: uma faixa estéreo 44100 Hz de
~107 s são ≈ 19 MB de PCM decodificado **mais** ≈ 19 MB no buffer do
OpenAL a cada `play`. Em aparelho de 1 GB isso é pico de memória na
troca de faixa — meça antes de adotar streaming/refill.

Limite conhecido dessa correção: **sem loop automático** no fim da
faixa. Ficar parado numa tela cuja música acabou fica mudo até o jogo
pedir `play` de novo. Loop de verdade pede refill por buffers já
consumidos (ou reabrir no ponto de loop) — trate como trabalho novo,
não como “um flag”.

## Onde a música toca: método

Não presuma que “menu tem música”. No build de referência:

- menu principal: só um efeito curto de abertura (sem fundo musical,
  igual ao original executado no Android);
- créditos e hi-score: faixas próprias;
- seleção: preview da música escolhida no widget de música;
- corrida: faixa da pista, com fade de entrada;
- fim de partida: jingles.

Para outro título, localize os chamadores de enfileirar música na
`.so` (símbolos do gerenciador de BGM), anote faixa/loop/fade por
módulo e confira no original. Volume zerado repetido no log
(`[bgm] volume 0.00`) costuma ser fade do gerenciador, não “arquivo
faltando” — cruze com os `open/play` do log antes de concluir.

## Diagnóstico rápido pelo log

```text
[bgm] open '<faixa>' -> gamedata/assets/<faixa> (<ch> ch, <Hz> Hz, <s> s)
[bgm] play '<faixa>' looping=<0|1> start=... loopFrom=...
[bgm] volume X/X -> gain Y
[bgm] alcOpenDevice failed; BGM silent     <- via 2 negada (doc 07)
```

Se `open` nem aparece para a tela esperada, o jogo não pediu a faixa
neste build/caminho — volte aos chamadores, não ao decoder.
