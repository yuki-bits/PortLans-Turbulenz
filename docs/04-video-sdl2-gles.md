# 04 — Vídeo: SDL2/GLES via dlopen

## Desenho do build de referência

O loader não linka SDL2/GLES estaticamente. Ele carrega em runtime
(`libSDL2`, `libEGL.so.1`, `libGLESv2.so.2`) e cai para um modo sem
janela quando algo falha, registrando
`[video] SDL_CreateWindow failed: ...; headless fallback` no log.
No aparelho o caminho é SDL2/KMSDRM do firmware apresentando GLES2
para a `.so` do jogo — sem X11, sem Wayland obrigatório.

## Regras que custaram horas

1. **Resolução original primeiro.** Rode na resolução em que o jogo
   foi feito (no build de referência, 640×480 no aparelho e no teste
   offscreen). Não reduza render, não invente padding, não compense
   UV antes de provar que o problema é esse.
2. **Screenshot/loops medidos:** no Termux use EGL offscreen com
   llvmpipe (`SDL_VIDEODRIVER=offscreen`). `--headless` puro aqui
   significa “sem contexto GL” e crasha dentro da init gráfica da
   `.so` — esperado, não é regressão.
3. **Um sintoma, uma variável.** Imagem distorcida se isola com log de
   viewport, matriz de projeção, posição e coordenada UV — uma
   hipótese por vez (doc 13). Mexer em assets está fora de questão.
4. Texturas do jogo são carregadas do APK extraído; se a imagem sai
   borrada/esticada com o resto certo, suspeite de viewport/UV antes
   de suspeitar do asset.

## Como ler o log de vídeo

Linhas úteis no log do loader:

```text
[host] dlopen libEGL.so.1      ok
[host] dlopen libGLESv2.so.2   ok
[video] headless mode (no SDL window)     <- so em teste sem contexto
[main] frame N rendered (X ms)            <- cadencia amostrada
```

Na sessão de referência em hardware: menu/seleção a ~16,7–18 ms e
corrida a ~33 ms/frame (640×480, Mali-G31). Use esses números como
**linha de base para comparar uma mudança**, não como promessa para
outro aparelho ou outro jogo.

## Problemas típicos

| Sintoma | Vias prováveis |
|---|---|
| Volta ao menu sem abrir, log limpo de vídeo | checou o pacote (doc 08) antes de culpar o GL |
| Tela preta com áudio | contexto/ apresentacao errada no aparelho; testar no Termux offscreen separa o problema |
| Imagem estreita/borrada só em painel | viewport/UV/matriz (doc 13), nunca o asset primeiro |
| Crash na init GL só no `--headless` | modo de teste sem contexto; usar `offscreen` |

## Desempenho (só depois do visual correto)

Ordem segura: provar a imagem certa → medir ms/frame por tela →
mudar **uma** coisa (resolução interna, por exemplo) → medir de novo
> manter só se melhorar sem borrar/esticar. Registrar antes/depois
no log. Otimizar cedo demais esconde o bug de viewport.
