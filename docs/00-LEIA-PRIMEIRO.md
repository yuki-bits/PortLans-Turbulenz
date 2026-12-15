# 00 — Leia primeiro

Este repositório guarda o conhecimento prático usado para fazer **um**
jogo de corrida Android nativo, da família Turbulenz, rodar em
portáteis Linux ARM64 (Anbernic RG35XX Plus/Knulli confirmado; R36S/
ArkOS testado com uma pendência de áudio documentada).

Não é um gerador automático de ports. É a base para repetir o caminho
com **outro** jogo da mesma família — sabendo onde o caminho quebra.

## O que está confirmado

- Loader AArch64 mapeando a `.so` do jogo com **0 símbolos não resolvidos**.
- Vídeo, entrada e saída limpa em hardware (doc 12).
- Música de corrida audível no aparelho com PipeWire depois da
  correção de buffer (doc 06).
- Menu navegável em aparelho sem analógico depois das correções de
  eixo e de botão duplicado (doc 05).

## O que não está confirmado

- Música de fundo no R36S/ArkOS (doc 07 — correção de launcher pronta,
  falta confirmação no aparelho).
- Qualquer outro jogo da engine, outra versão do mesmo APK, APK split,
  ou aparelho não listado no doc 12.
- Loop automático de música no fim da faixa (limite conhecido, doc 06).

## Regra de ouro

O jogo é `.so` + assets. **Não reescreva o jogo.** Faça o loader rodar
a `.so` original e neutralize só o que é exclusivo de Android
(JNI/Java, permissões, lojas, login). Quando algo falhar, descubra a
camada primeiro: jogo, loader/adaptador ou launcher/pacote (doc 01).

## Arquivos

1. `01-visao-geral-do-port.md` — as 3 camadas e o fluxo completo.
2. `02-como-o-jogo-turbulenz-funciona.md` — APK, `.so`, assets, prefs.
3. `03-preparacao-do-ambiente-e-build.md` — Termux, zig cc, glibc 2.17.
4. `04-video-sdl2-gles.md` — SDL2/GLES via dlopen, teste offscreen.
5. `05-entrada-controles-e-analogicos.md` — tabela de códigos, eixos, mapeador.
6. `06-jni-bgm-e-musica.md` — despacho JNI e música de fundo.
7. `07-audio-por-sistema.md` — Knulli × ArkOS, dmix, diagnóstico.
8. `08-empacotamento-launcher-e-entrega.md` — zip traga-seu-APK.
9. `09-checklist-e-erros-para-evitar.md` — fazer × não fazer.
10. `10-comandos-uteis.md` — comandos de inspeção, teste e log.
11. `11-tutorial-passo-a-passo.md` — do APK ao pacote, em ordem.
12. `12-compatibilidade-aparelhos.md` — matriz por aparelho/CFW.
13. `13-causas-de-crash-e-tela-preta.md` — sintoma → causa → correção.
14. `14-creditos-e-licencas.md` — créditos e licenças.
15. `15-hashes-e-versoes.md` — builds do loader de referência.
16. `16-mapa-do-projeto.md` — onde fica cada arquivo.
17. `17-perguntas-frequentes.md` — respostas diretas.

## Créditos (resumo)

- Jogo de referência: autor original (nada dele é distribuído aqui).
- Port/loader: **YUKI BITS**.
- Criar pacotes públicos: manter só esses créditos essenciais —
  port, jogo original e ferramentas. Sem história do projeto.
