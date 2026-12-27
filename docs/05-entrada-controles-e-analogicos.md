# 05 — Entrada, controles e analógicos

## Fonte da verdade: a `.so` de cada jogo

Codes de botão/eixo se lêem da **própria lib do jogo** (no build de
referência, a tabela nome↔código da engine). Não se infere por
keycode Android, por índice SDL ou por “achismo” de log.

Tabela do build de referência (confirme no seu título antes de usar):

| Botão | Código |
|---|---|
| A / B / X / Y | 0 / 1 / 2 / 3 |
| Start / Select / View | 4 / 5 / 6 |
| Pause (ou L3) | 7 |
| L1 / R1 | 8 / 9 |
| Cima / Baixo / Esq / Dir | 10 / 11 / 12 / 13 |
| L2 / R2 | 14 / 15 |

Semântica por tela também se lê dos handlers: no build de referência,
Start inicia pelo menu principal, confirma na seleção e pausa na
corrida; Select confirma o item focado (o primeiro aperto pode só
criar o foco); B volta. Outro jogo pode mapear diferente.

## Como o menu anda (o erro mais caro)

Nos widgets desta engine, a navegação é conduzida pelo **estado
analógico**: um handler converte direção do stick em botões virtuais
10–13 **por borda**, com limiar |eixo| > 0,5. Segurar o stick não
repete a cada frame neste caminho; cada mudança de direção é um passo.

Consequência prática em aparelho sem analógico:

1. Sintetizar **os dois eixos** do D-pad:
   `digital_analog=1` → esq/dir em `lx`, cima/baixo em `ly`,
   R2 em `rt`/acelerador, L2 em `lt`/freio.
   Só `lx` = menu vertical morto (bug real do build inicial).
2. **Não somar botão com eixo.** Se o mesmo aperto do D-pad gera o
   código 10–13 **e** a deflexão do eixo, a engine anda duas vezes:
   sintomas “pula uma opção” e “personagem pula de 2 em 2”.
   Correção do pacote: `up/down/left/right = -1` no `input-map.txt`
   mantendo a síntese de eixos. A corrida não muda (direção é por `lx`).
3. Se o seu adaptador não sintetiza eixos, o caminho inverso vale:
   códigos de botão ligados e síntese desligada. **Um caminho só.**

## Nome de gamepad anunciado importa

A engine classifica o controle pelo **nome** anunciado em
`nativeControllerState`, procurando substrings (case-insensitive).
Exemplos da tabela interna observada: `box 360 pad` → Xbox 360
com fio; `box 360 wireless` → sem fio; `generic x-box` → Xbox
genérico; `thunder` → ASB Gamepad; sem casamento → genérico.

Lição medida: anunciar `"Xbox 360 (wired)"` não casou substring
nenhuma e continuou genérico. O nome que registrou Xbox foi
`"Xbox 360 pad"` (contém `box 360 pad`). Para outro título, extraia
a tabela de substrings da `.so` dele antes de escolher o nome —
e confirme no log (`CONNECTED ('<nome>')`).

## Mapeador e calibragem

- O mapeador grava códigos **físicos** (evdev `BTN_*` / SDL) no
  `input-map.txt` e marca `input-calibrated.txt`.
- **Não distribua** o par calibrado de um aparelho: cada firmware/
  controle pode trocar raw codes (inclusive Start/Select em device
  separado, ex.: `gpio-keys`).
- Emergência sem mapeador: o log imprime por evento
  `phys <nome> down src=... raw=... -> engine <codigo>`, e o mapa
  aceita `evdev_<nome> = <raw>` / `sdl_<nome> = <raw>`.
- SDL e evdev ao mesmo tempo podem cruzar Start/Select/L1/L2 em
  alguns firmwares: `input_source = auto|sdl|evdev` resolve por log,
  não por palpite. `swap_start_select = 1` troca Start↔Select na engine.

## Deadzone e inversão

- `deadzone` (referência: 0,15) zera eixo perto do centro no envio ao jogo.
- `invert_y = 1` inverte `ly/ry` depois da síntese. Se cima/baixo
  nascer invertido no seu aparelho, ajuste aqui — uma variável por vez,
  com o log `analog lx=... ly=...` como prova.

## Saída do jogo (garantia multi-CFW)

Segurar **Start + Select** (botões físicos, ~0,8 s) fecha o jogo. A
combinação é do loader, aplicada **antes** da tradução para a engine:
funciona igual em Knulli, ArkOS e dArkOS porque depende só dos códigos
físicos capturados pelo mapeador (`evdev_start/select` ou
`sdl_start/select` no `input-map.txt`), nunca de um caminho de CFW.

Evidência no log do aparelho (R36S/ArkOS, sessões reais):

```text
[input] phys select down src=evdev raw=310 -> engine 5
[input] phys start down src=evdev raw=311 -> engine 4
[input] Select/Menu+Start held: quitting
[main] milestone 3 OK (.... frames)
```

Notas:

- No R36S os físicos são `evdev 310/311`; no build calibrado do
  teoricamente H700/Knulli aparecem os mesmos papéis — sempre releia o
  `raw=` do log do seu aparelho antes de editar o mapa.
- Apertar Start ou Select **sozinhos** continua indo para a engine
  (PLAY/pausa e confirmação de foco); só o par segurado sai.
- Se o combo não disparar, confira nesta ordem: (1) os dois eventos
  `phys ... down` aparecem no log? (2) `input_source` está capturando a
  fonte certa (auto/sdl/evdev)? (3) o par foi segurado ~0,8 s, não um toque?
- Manter os códigos da engine (Start=4, Select=5) intactos é o que
  preserva o comportamento nos menus em todos os CFWs.
