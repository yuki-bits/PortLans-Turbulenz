# 14 — Créditos e licenças

## Jogo

- Todos os direitos do jogo de referência pertencem ao seu autor.
- Este repositório não redistribui o jogo, seus assets, suas
  bibliotecas nem saves. Nomes de jogos/empresas foram omitidos
  aqui de propósito; num pacote de um título específico, mantenha
  os créditos essenciais do autor original.

## Port

- **YUKI BITS** — loader de compatibilidade Bionic/JNI para ARM64
  Linux, adaptador do build de referência, launcher, mapeador de
  controles e esta documentação.
- Nos pacotes públicos, a assinatura do porter é somente **YUKI BITS**.

## Engine e componentes

| Componente | Uso | Licença (confirme no upstream) |
|---|---|---|
| Engine do jogo (família Turbulenz) | executada via loader; não incluída | proprietária de cada título |
| SDL2 | janela/entrada e carregamento de GL | zlib |
| OpenAL Soft (sistema) | SFX da engine e BGM do loader | LGPL |
| dr_mp3 | decodificação MP3 do BGM | domínio público / MIT — confirme a versão |
| zlib | zipread/texturas compactadas | zlib |
| Zig | compilação cruzada glibc 2.17 | MIT |
| PortMaster | formato `port.json` e instalação em `ports/` | scripts do projeto PortMaster |

## Ferramentas de desenvolvimento

- Termux + proot-distro Debian, llvmpipe (teste headless).
- Python 3 (stdlib): `tools/inspect_apk.py`, empacotamento.
- `readelf`/`nm`/`strings`/`objdump`: inspeção de `.so` e do loader.
- Samba/`smbclient`: leitura de log e aplicação de correções no aparelho.

## Observações

- Confirme a licença exata de cada componente na versão que você
  redistribuir; este doc lista as usuais, não substitui o upstream.
- Componentes sob LGPL (OpenAL Soft) pedem atenção ao linkar/redistribuir.
- Não remova créditos do jogo, do port ou das ferramentas.
- Este repositório (documentação, ferramentas e template) está sob
  **MIT** — ver [LICENSE](../LICENSE). Isso não cobre o jogo nem
  suas bibliotecas.
