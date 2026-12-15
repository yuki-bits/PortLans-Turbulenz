# <Titulo do jogo> — PortMaster (YUKI BITS)

<Titulo> Android (arm64) rodando num loader nativo de compatibilidade
Bionic/JNI para Linux ARM64. Sem emulador. **Traga seu APK** — este
pacote nao contem dados do jogo.

## Instalacao

1. Descompacte na pasta `ports` do cartao
   (Knulli: `/userdata/roms/ports` · ArkOS/dArkOS: `/roms/ports`).
2. Copie o seu APK arm64-v8a para `<slug>/gamedata/`.
3. Abra `<Titulo>` no menu Ports. Na primeira abertura ele extrai
   `lib/` e `assets/` do seu APK sozinho e abre o mapeador de botoes
   (aperte cada botao quando a tela pedir; salva e fecha sozinho).

## Controles (ajuste para o seu aparelho)

| Botao | Acao |
|---|---|
| D-pad | navegar / direcao |
| R2 / L2 | acelerador / freio (se aplicavel) |
| A / B | confirmar / voltar |
| Start | jogar / pausar |
| Select | confirmar o item focado |
| Start+Select (segurar) | sair |

## Deu problema?

O log fica na pasta do jogo (`port.log` ou o nome configurado no
launcher). Mande esse arquivo para quem te passou o port.

## Creditos

- Port e loader: **YUKI BITS**
- Jogo original: <autor original>
- Ferramentas: SDL2, OpenGL ES 2.0, OpenAL, dr_mp3,
  `zig cc -target aarch64-linux-gnu.2.17`

Projeto de fa, sem afiliacao com os autores do jogo.
Este pacote nao contem dados do jogo: use a sua copia do APK.
