# 08 — Empacotamento, launcher e entrega

## Modelo: traga seu APK

O zip público contém **só código nosso**. O jogador coloca o próprio
APK em `gamedata/`; na primeira abertura o launcher extrai `lib/` e
`assets/` dele. Nenhum asset, `.so` do jogo, save ou log vai no pacote
— confira com a listagem antes de enviar (abaixo).

## Árvore instalada (o que o jogador deve ver)

```text
ports/                                   (raiz em /userdata/roms ou /roms)
├── <Titulo>.sh                          <- aparece no menu de Ports
├── <Titulo> - Mapear Botoes.sh          <- opcional, se o loader suportar
└── <slug>/
    ├── <loader>                         <- binario do adaptador
    ├── input-map.txt                    <- codigos da engine + notas de calibragem
    ├── logo.png / intro.mp4             <- arte propria (opcionais)
    └── gamedata/
        ├── LEIA-ME.txt
        └── <APK do jogador>.apk         <- unico arquivo do jogo no cartao
            (lib/, assets/, save/ sao gerados na 1a abertura)
```

Erros de instalação que imitam bug de port:

- zip descompactado criando pasta dentro de pasta
  (`ports/<slug>/<slug>/...`) — o `.sh` some do menu ou não acha o APK;
- APK descompactado dentro de `gamedata/` em vez do arquivo solto;
- `.sh` da raiz de `ports/` não sobrescrito ao atualizar (o launcher
  de áudio do doc 07 mora nele — sem ele, a correção não roda);
- `input-calibrated.txt` emprestado de outro aparelho no pacote.

## Launcher: o que ele faz, em ordem

1. `cd` para a pasta do jogo e garante o executável do loader.
2. Se faltam `lib/` ou `assets/` extraídos, localiza o primeiro
   `*.apk` em `gamedata/` (ou ao lado, em `ports/`) e extrai
   `lib/arm64-v8a/*` + `assets/*` com `unzip`, caindo para Python
   `zipfile` se o `unzip` falhar. Sem APK: grava o erro no log e sai.
3. Ajusta o ambiente de áudio conforme o sistema (doc 07) e registra
   a decisão no log.
4. Executa o loader com `gamedata` e anexa stdout/stderr ao log do pacote.

Na primeira abertura o loader abre o mapeador de botões se não houver
`input-calibrated.txt`; ele salva o mapa físico e fecha sozinho.

## port.json (PortMaster)

Campos usados no build de referência — ajuste só os valores:

```json
{
  "version": 4,
  "name": "<slug>.zip",
  "items": ["<Titulo>.sh", "<slug>"],
  "items_opt": ["<Titulo> - Mapear Botoes.sh"],
  "attr": {
    "title": "<Titulo>",
    "porter": ["YUKI BITS"],
    "desc": "<Titulo> Android (arm64) via loader nativo Bionic/JNI. Bring your own APK.",
    "inst": "Copie seu APK arm64 para <slug>/gamedata/ e abra pelo menu Ports.",
    "genres": ["<genero>"],
    "arch": ["aarch64"],
    "exp": true,
    "min_glibc": "2.17"
  }
}
```

`min_glibc` tem de bater com o `readelf -V` do loader (doc 03). Um
modelo editável completo está em `template/port.json` deste repo.

## Conferência do zip antes de enviar

```sh
unzip -l pacote.zip
# nao pode conter: *.apk, *.so do jogo, assets/, saves, input-calibrated.txt
sha256sum pacote.zip
```

E uma pasta do pacote por vez para testar pelo nome: se houver dois
zips parecidos na mesma pasta, renomeie o antigo para
`_nao-testar-antiga/` em vez de confiar na memória de qual é o novo.

## Créditos no pacote

Só o essencial: **YUKI BITS** (port), o jogo original e as ferramentas
(SDL2, OpenAL, dr_mp3, compilador). Sem história do projeto, sem
nome pessoal, sem lore. Modelo em `template/README-PORT.md`.
