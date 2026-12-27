# Compatibilidade por aparelho

Este documento separa o que foi **confirmado em teste** do que está
**preparado mas pendente de confirmação**. Não generalize a partir de
um aparelho para o outro, nem de um jogo para outro da mesma engine.

A referência é **um** jogo de corrida Android nativo (arm64, APK único)
rodando num loader Bionic/JNI próprio. Outro título da família — ou
outra versão do mesmo título — pode mudar lib principal, JNI, tabela
de controles e faixas de áudio.

## Matriz resumida

| Aparelho / CFW | Vídeo | Entrada | Áudio (SFX) | Música (BGM) | Estado |
|---|---|---|---|---|---|
| Anbernic RG35XX Plus / Knulli | SDL2/GLES do firmware, 640×480 | evdev+SDL, mapeador, D-pad→eixos | toca | toca (faixa inteira após correção de buffer) | **confirmado em hardware** (menu, seleção, corrida, saída limpa) |
| R36S / ArkOS ou dArkOS | abre e roda | idem, gamepad reconhecido como Xbox pelo nome anunciado | toca | **bloqueada no log** (`alcOpenDevice failed`); diagnóstico por sessão feito no aparelho (27/12); launcher v9 que respeita o dmix do usuário aplicado, **aguardando sessão de confirmação** | vídeo/entrada/SFX confirmados; música pendente |
| Termux + proot Debian (dev) | EGL offscreen llvmpipe 640×480 | teclado/selftest sintético | driver nulo no teste | decodifica/abre com driver nulo | **confirmado** (`milestone 3 OK`, exit 0) |
| Outros H700/ArkOS | — | — | — | — | **não testado** — não prometa |

## RG35XX Plus / Knulli — o que foi confirmado

- Libs do APK mapeadas com 0 símbolos não resolvidos; entrada na engine OK.
- Navegação de menu nos dois eixos depois das correções do doc 05
  (antes: vertical parado; depois: pulando item).
- Corrida a ~33 ms/frame (~30 fps) em 640×480, Mali-G31; menu a ~60 fps.
- SFX e música de corrida audíveis; menu principal **sem música no
  original** (só um efeito curto de abertura) — conferido no Android.
- Saída limpa com Start+Select segurando; sem crash no log da sessão.

## R36S / ArkOS — o que foi confirmado e o que não foi

Confirmado por log de teste enviado pelo aparelho:

- Jogo abre, extrai o APK, roda as telas e a corrida.
- Gamepad anunciado e classificado; navegação e corrida respondem.
- **SFX toca.** Ou seja: a engine abriu o dispositivo de áudio.
- **Música não toca:** toda tentativa de BGM registra
  `alcOpenDevice failed; BGM silent` mesmo com a faixa decodificando
  certo. Sem PipeWire utilizável e sem servidor Pulse na sessão do
  port, a segunda abertura do dispositivo (a do BGM) é negada.

Preparado, **ainda sem confirmação no aparelho**: launcher que força
ALSA + dmix (`ALSOFT_DRIVERS=alsa`, `ALSA_CONFIG_PATH` gerado com a
placa detectada) quando não há socket PipeWire. O log do launcher deve
conter a linha `YUKIBITS AUDIO: alsa/dmix CARD=...`. Sem essa linha,
o teste não rodou o launcher novo. Detalhes no doc 07.

## Termux (desenvolvimento) — o que foi confirmado

- `SDL_VIDEODRIVER=offscreen` + llvmpipe: renderiza e fecha limpo
  (600 e 2400 frames nos testes).
- `--headless` puro cai na inicialização de GL por falta de contexto.
  Isso é limitação do modo de teste, não defeito do port no aparelho.

## O que NÃO afirmar

- Não diga que “funciona em R36S” sem distinguir SFX de música.
- Não diga que outro jogo Turbulenz funciona porque este funcionou.
- Não diga que um APK mais novo do mesmo jogo funciona sem inspecionar
  lib/JNI/ABI dele (doc 02 e `tools/inspect_apk.py`).
- Não trate correção de launcher como validada sem o log do aparelho.

## Como enviar um relato

Abra uma issue com o template **Relato de compatibilidade** e informe:

- aparelho, CFW e versão;
- versão do loader (doc 15) e se o `.sh` da raiz de `ports/` foi o do pacote;
- sintoma por parte: imagem, SFX, música, controles, saída;
- linhas do log do pacote: `YUKIBITS AUDIO`, `nativeControllerState`,
  `analog lx/ly`, `[bgm] open/play`, `alcOpenDevice`, tempos de frame;
- resultado do teste no Termux, se houver.

> Não anexe APK, assets extraídos, saves de terceiros nem dados pessoais.
> Trechos do log bastam — e remova IPs/usuários antes de postar.
