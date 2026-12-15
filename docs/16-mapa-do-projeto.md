# 16 — Mapa do projeto

## Este repositório

```text
PortLans-Turbulenz/
├── README.md                    # visão geral e índice
├── COMPATIBILIDADE.md           # matriz curta por aparelho
├── CHANGELOG.md                 # histórico do loader de referência
├── AGRADECIMENTOS.md            # créditos essenciais
├── LICENSE                     # MIT (docs e ferramentas)
├── index.md                     # página inicial da wiki (Pages)
├── _config.yml / _layouts/ / assets/   # tema da wiki
├── docs/00..17                  # base de conhecimento (ordem de leitura)
├── tools/
│   ├── inspect_apk.py           # inspetor de APK (stdlib, somente leitura)
│   └── reference-loader/
│       ├── README.md            # limites do patch
│       └── patch-reference-loader.py
├── template/                    # esqueleto de UM pacote traga-seu-APK
│   ├── run.sh                   # launcher (preencher os 4 nomes no topo)
│   ├── map-buttons.sh           # launcher do mapeador (se o loader suportar)
│   ├── input-map.txt            # modelo comentado, códigos a confirmar
│   ├── port.json                # modelo PortMaster v4
│   ├── README-PORT.md           # modelo de README do pacote
│   └── gamedata-LEIA-ME.txt     # texto da pasta gamedata vazia
└── .github/                     # templates de issue + checks
```

Não entram, por desenho: APK, assets extraídos, `.so` de jogos,
saves, logs completos, binários do jogo e o núcleo C do loader de
referência. O que é código executável aqui é pequeno e testado:
o inspetor, o patch documentado e os templates de shell.

## Pacote de um port (referência, fora deste repo)

```text
<slug>.zip
├── <Titulo>.sh + <Titulo> - Mapear Botoes.sh
├── port.json / README.md / CREDITOS.txt / LEIA-ME-INSTALACAO.txt
└── <slug>/
    ├── <loader>                 # um binario por adaptador
    ├── input-map.txt            # codigos da engine (sem calibragem alheia)
    ├── logo.png / intro.mp4     # arte propria (opcionais)
    └── gamedata/LEIA-ME.txt     # o APK e do jogador
```

## Onde mora cada tipo de arquivo no projeto local

| Tipo | Lugar certo | Lugar errado |
|---|---|---|
| ZIP atual p/ teste | pasta de entrega do projeto (um só, nome claro) | solto na raiz de `ports/` do cartão |
| Versões antigas/backups | pasta do projeto no Android (`_nao-testar-antiga/`) | dentro de `ports/` no cartão |
| Logs do aparelho | pasta do projeto (diagnóstico) | commitados neste repo |
| APK de referência | pasta local do dono, fora de qualquer zip público | dentro do pacote distribuível |

## Nomenclatura

- Um zip “atual” por pasta, com nome que diga a versão
  (`TESTAR_ESTA-...` no fluxo de trabalho local).
- Versões superadas vão para `_nao-testar-antiga/` no mesmo dia em
  que a nova entra — nunca duas “finais” lado a lado.
