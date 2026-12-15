# PortLans Turbulenz — base de conhecimento de ports

> **Status:** documentação escrita a partir de **um** port concluído de um
> jogo de corrida Android nativo da família Turbulenz, para
> **Anbernic RG35XX Plus com Knulli**. Um segundo aparelho
> (R36S/ArkOS) foi usado em teste de áudio. Isto **não** é um motor
> automático de ports e **não garante** que outro jogo da mesma engine
> funcione sem adaptador próprio.
>
> **English (short):** Practical notes for running a native Android game
> from the Turbulenz family on ARM64 Linux handhelds through a
> Bionic/JNI compatibility loader. One reference title was tested;
> every other game must be inspected and adapted separately.
> Bring-your-own-APK; no game files are distributed here.

Método documentado: mapear a `.so` ARM64 do APK num loader Linux
AArch64 (relocações, shims Bionic, JNI falso), vídeo SDL2/GLES2,
áudio OpenAL do sistema (SFX da engine + BGM própria via dr_mp3),
entrada SDL/evdev traduzida pros códigos da engine, pacote
PortMaster no modelo **traga seu APK**.

---

## Antes de tudo: leia isto

- **Uso pessoal.** Sirva-se da sua cópia do jogo para o seu aparelho.
- Este repositório **não inclui** APK, assets, `.so` do jogo, saves,
 logs completos de terceiros nem binários do jogo. Inclui
  documentação, um inspetor de APK em Python e um esqueleto de pacote.
- Os direitos do jogo de referência pertencem ao autor original.
  O port de referência é de **Yuki Bits**; nos pacotes públicos a
  assinatura do porter é só **YUKI BITS**.
- **Compatibilidade não é herdada da engine.** Outra versão do mesmo
  jogo, outro título da família ou um APK split já mudam lib, JNI e
  controles. Inspecione cada APK (doc 02) antes de prometer qualquer coisa.
- Nomes de jogos e de empresas de jogos foram omitidos de propósito
  neste repositório. Onde um detalhe é específico da referência, o
  texto diz “no build de referência”.

---

## Comece por aqui

| # | Documento | Conteúdo |
|---|---|---|
| 00 | [Leia primeiro](docs/00-LEIA-PRIMEIRO.md) | escopo, regra de ouro, o que está confirmado |
| 01 | [Visão geral](docs/01-visao-geral-do-port.md) | as 3 camadas: jogo, loader/adaptador, pacote |
| 02 | [Como o jogo funciona](docs/02-como-o-jogo-turbulenz-funciona.md) | APK, `.so`, assets, prefs, módulos |
| 03 | [Ambiente e build](docs/03-preparacao-do-ambiente-e-build.md) | Termux/proot, zig cc, glibc 2.17, checks |
| 04 | [Vídeo](docs/04-video-sdl2-gles.md) | SDL2/GLES2 via dlopen, offscreen no Termux, KMSDRM |
| 05 | [Entrada e controles](docs/05-entrada-controles-e-analogicos.md) | tabela da `.so`, `lx/ly`, D-pad sem duplicar, mapeador |
| 06 | [JNI, BGM e música](docs/06-jni-bgm-e-musica.md) | despacho JNI, MediaPlayer, buffer de faixa inteira |
| 07 | [Áudio por sistema](docs/07-audio-por-sistema.md) | PipeWire × Pulse × ALSA/dmix; `alcOpenDevice` |
| 08 | [Empacotamento](docs/08-empacotamento-launcher-e-entrega.md) | traga-seu-APK, zip, `port.json`, hashes |
| 09 | [Checklist](docs/09-checklist-e-erros-para-evitar.md) | fazer × não fazer |
| 10 | [Comandos úteis](docs/10-comandos-uteis.md) | inspeção, build, teste, log, Samba |
| 11 | [Tutorial passo a passo](docs/11-tutorial-passo-a-passo.md) | do APK ao pacote, em ordem |
| 12 | [Compatibilidade](docs/12-compatibilidade-aparelhos.md) | matriz testado × pendente |
| 13 | [Crash, tela preta e sem som](docs/13-causas-de-crash-e-tela-preta.md) | sintoma → causa → correção → confirmação |
| 14 | [Créditos e licenças](docs/14-creditos-e-licencas.md) | quem fez o quê, licenças upstream |
| 15 | [Hashes e versões](docs/15-hashes-e-versoes.md) | builds do loader de referência |
| 16 | [Mapa do projeto](docs/16-mapa-do-projeto.md) | estrutura deste repo e do pacote |
| 17 | [Perguntas frequentes](docs/17-perguntas-frequentes.md) | respostas curtas e diretas |

Atalhos:

- **Primeira vez?** Leia o [tutorial](docs/11-tutorial-passo-a-passo.md).
- **Sem som / música some?** Vá para [07](docs/07-audio-por-sistema.md) e [13](docs/13-causas-de-crash-e-tela-preta.md).
- **Menu pula item?** Leia [05](docs/05-entrada-controles-e-analogicos.md).
- **Vai empacotar?** Use o [checklist](docs/09-checklist-e-erros-para-evitar.md).

---

## O que funcionou no build de referência

- Mapear a `.so` principal ARM64 do jogo com **0 símbolos não resolvidos**
  e `JNI_OnLoad` retornando a versão esperada pela engine.
- Rodar em 640×480 **sem mexer nos assets**: menu/seleção a ~60 fps,
  corrida a ~33 ms/frame (~30 fps) num Mali-G31 640×480 — jogo pesado
  nessa parte, medido no log, não escondido.
- Controles corretos no aparelho sem analógico depois de três correções:
  sintetizar `lx` **e** `ly` do D-pad; suprimir o código de botão do
  D-pad quando o eixo sintetizado já navega; anunciar um nome de
  gamepad que a engine classifica como Xbox.
- Música de corrida completa depois de enfileirar a faixa inteira no
  OpenAL (o loader antigo enfileirava só ~4 s).
- Pacote PortMaster limpo: zip só com código/launcher, APK colocado
  pelo jogador em `gamedata/`, extração automática na primeira abertura.

Detalhes e limites em [COMPATIBILIDADE.md](COMPATIBILIDADE.md). Leia a
matriz antes de afirmar que qualquer aparelho ou outro jogo funciona.

## As três camadas

1. **Jogo** (`.so` + assets + prefs): não reescreva; extraia o que o APK traz.
2. **Loader/adaptador** (C/ARM64 Linux): mapeia a `.so`, finge o JNI/Java
   esperado e traduz vídeo/áudio/entrada do sistema.
3. **Launcher/pacote** (shell + `input-map.txt`): extrai o APK na primeira
   abertura, escolhe áudio/controles por aparelho e grava o log.

Quando algo falha, primeiro descubra **em qual camada** está o erro.

## Regras de ouro

1. **Leia a tabela de controles na `.so` de cada jogo.** Nunca chute
   código por eixo/keycode de log.
2. Build do loader mirando **glibc antiga** (`aarch64-linux-gnu.2.17`);
   confira com `readelf -V`. Glibc nova quebra no CFW antigo.
3. **Menu que anda pelo eixo não pode receber botão+eixo do mesmo aperto.**
4. Em aparelho sem analógico, sintetize **os dois eixos** a partir do
   D-pad (só `lx` deixa o menu vertical morto).
5. **Nome de gamepad anunciado é parte da configuração**: a engine
   classifica por substring. Nome bonito que não casa substring nenhuma
   vira “genérico”.
6. Música: decodificar a faixa inteira não basta — tem de **enfileirar**
   a faixa (ou fazer streaming com refill). Buffer curto = música que some.
7. **Não guarde backup, zip velho nem log dentro de `ports/` no cartão.**
   Backup fica na pasta do projeto; no cartão fica só o jogo rodando.
8. Antes de distribuir: zip **sem** APK/assets/`.so` do jogo, e confira
   a listagem. `input-calibrated.txt` de um aparelho não vai no zip do outro.

## Erros que mais custam tempo

| Sintoma | Causa provável | Correção |
|---|---|---|
| jogo nem abre, volta pro menu | APK fora de `gamedata/` ou pasta aninhada no zip | doc 08; conferir a árvore instalada |
| `/lib/...so: cannot open` / `GLIBC_2.xx not found` | lib errada ou build em glibc nova | doc 03 |
| menu não anda pra cima/baixo | `ly` nunca sintetizado | doc 05 |
| menu **pula** uma opção por aperto | botão D-pad + eixo juntos | doc 05 (`up/down/left/right = -1` quando o menu anda pelo eixo) |
| música toca ~4 s e some | só os primeiros buffers foram enfileirados | doc 06 |
| SFX toca, música muda | 2º `alcOpenDevice` negado (ALSA ocupado) | doc 07 |
| tudo mudo | dispositivo/driver de áudio do sistema | doc 07/13 |

## Estrutura do repositório

```text
PortLans-Turbulenz/
├── README.md                  # este arquivo
├── COMPATIBILIDADE.md         # matriz por aparelho (testado × pendente)
├── CHANGELOG.md               # versões do loader de referência
├── AGRADECIMENTOS.md          # créditos e licenças
├── docs/                      # base de conhecimento (00 a 17)
├── tools/inspect_apk.py       # inspetor de APK (stdlib, só leitura)
├── tools/reference-loader/    # patch do build de referência + limites
├── template/                  # esqueleto de pacote traga-seu-APK
├── index.md                   # página inicial (GitHub Pages)
└── _layouts/ + assets/        # tema da wiki
```

O núcleo C completo do build de referência **não** está neste
repositório (ver doc 16). O que está aqui é o método, as ferramentas
pequenas e o esqueleto — o suficiente pra reproduzir o caminho e
saber onde olhar quando travar.

## Créditos

- **Jogo de referência:** autor original (direitos reservados; nada do
  jogo é distribuído aqui).
- **Port/loader:** **YUKI BITS**.
- **Ferramentas:** SDL2, OpenAL Soft, dr_mp3, Zig, PortMaster
  (detecção de ambiente) — licenças no doc 14.

## Licença

Documentação e ferramentas em **MIT** (veja [LICENSE](LICENSE)).
O jogo e seus assets não estão incluídos nem cobertos por esta licença.

> Projeto hobista e didático. Use apenas cópias suas dos jogos e
> respeite as leis e licenças do seu país.
