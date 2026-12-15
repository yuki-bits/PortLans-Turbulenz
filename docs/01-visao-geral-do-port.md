# 01 — Visão geral do port

Um port desta família tem três camadas. Misturar as camadas é como
se perde tempo: sintoma de áudio corrigido “no jogo”, sintoma de menu
corrigido “no launcher”, sem evidência de qual camada falhou.

```text
APK do jogador (a cópia dele)
  lib/arm64-v8a/*.so  +  assets/*  +  classes.dex (so para leitura)
        │
        ▼  extracao na 1a abertura (launcher, doc 08)
gamedata/lib/...  gamedata/assets/...  gamedata/save/
        │
        ▼
[Camada 2] Loader/adaptador (nosso, ARM64 Linux)
  mapeia a .so, relocacoes, shims Bionic, JNI falso,
  video SDL2/GLES2, audio OpenAL, entrada SDL/evdev
        │
        ▼
[Camada 1] Jogo (.so + assets originais, intocados)
  modulos de menu/selecao/corrida/opcoes, BGMManager, saves em prefs
        ▲
        │ stdout/stderr
[Camada 3] Launcher/pacote (shell)
  extrai o APK, escolhe audio por aparelho, roda o loader,
  grava o log do pacote (nome configurado no launcher)
```

## Camada 1 — o jogo

É um binário Android nativo. A `.so` principal concentra a engine do
jogo e chama de volta para Java por JNI (atividade, arquivos, som,
controles). Os assets são descriptografados/comprimidos no formato da
engine e lidos por nome (`doLoadFile`). Nada disso é editado no port.

## Camada 2 — loader/adaptador

Dois pedaços com donos diferentes:

- **Núcleo reutilizável:** mapeador ELF AArch64, relocações, shims
  Bionic, despacho JNI genérico, vídeo, áudio, entrada, intro,
  mapeador de botões, tela de carregamento, watchdog de saída.
- **Adaptador do jogo:** nomes JNI exatos, tabela de códigos de
  botão/eixo **dessa** `.so`, comportamento de stubs (capabilities,
  licença, volumes), nome de gamepad anunciado, arquivos de prefs.

Trocar de jogo = manter o núcleo, refazer o adaptador (doc 11).

## Camada 3 — launcher/pacote

Shell que roda na pasta `ports/`: localiza o APK em `gamedata/`,
extrai `lib/` e `assets/` na primeira vez, ajusta o ambiente de áudio
por sistema (doc 07) e executa o loader com o log anexado.

## Fluxo de diagnóstico (sempre nesta ordem)

1. O loader sobe? (`0 unresolved`, `JNI_OnLoad`)
2. A imagem está na resolução original? (viewport/matriz/UV — doc 04)
3. O controle chega certo? (código + eixo por tela — doc 05)
4. O áudio certo abre? (SFX da engine × BGM do loader — docs 06/07)
5. Só então: desempenho/memória, uma mudança medida por vez.

## Modelo de distribuição

**Traga seu APK.** O zip público contém só código nosso (loader,
launcher, mapas, logo/intro próprios). O jogador coloca o APK da
cópia dele em `gamedata/` e a primeira abertura extrai o necessário.
Nenhum asset, `.so` ou save do jogo viaja no pacote.
