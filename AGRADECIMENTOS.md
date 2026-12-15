# Créditos e licenças

## Jogo de referência

- Todos os direitos do jogo original pertencem ao seu autor.
- Este repositório não distribui o jogo, seus assets nem suas bibliotecas.
- Nomes de jogos e de empresas de jogos foram omitidos aqui de propósito.

## Port

- **YUKI BITS** — loader Bionic/JNI para ARM64 Linux, adaptador do
  build de referência, launcher, mapeador de controles e esta
  documentação. Nos pacotes públicos distribuíveis, a assinatura do
  porter é somente **YUKI BITS**.

## Engine e componentes

| Componente | Uso no port | Licença (confirme no upstream) |
|---|---|---|
| Engine do jogo (família Turbulenz) | executada via loader; não redistribuída | proprietária — pertence ao autor de cada jogo |
| SDL2 | vídeo, entrada e abertura de dispositivos | zlib |
| OpenAL Soft (biblioteca do sistema) | SFX da engine e BGM do loader | LGPL |
| dr_mp3 | decodificação de MP3 do BGM | domínio público / MIT — confirme a versão usada |
| zlib | descompressão de assets/zip | zlib |
| Zig (compilador) | build `aarch64-linux-gnu.2.17` | MIT |
| PortMaster (`port.json`/detecção) | instalador e detecção de ambiente | projeto PortMaster — confirme no upstream |

## Ferramentas de desenvolvimento

- Termux + proot-distro Debian (teste headless com llvmpipe).
- Python 3 (inspetor de APK, empacotamento).
- `readelf`, `nm`, `strings`, `objdump` (diagnóstico da `.so`).
- Samba/`smbclient` (leitura de log e envio de correção ao aparelho).

## Observações

- As licenças acima são as usuais de cada projeto; **confirme no
  repositório oficial** da versão que você usar antes de redistribuir.
- OpenAL Soft é LGPL: respeite as condições dela ao redistribuir
  binários que a carreguem.
- Não remova créditos do jogo original, do port ou das ferramentas
  ao reutilizar este material.

## Licença deste repositório

Documentação, ferramentas e template sob **MIT** (veja [LICENSE](LICENSE)).
Isso não cobre o jogo, seus assets nem suas bibliotecas, que continuam
pertencendo aos seus autores.
