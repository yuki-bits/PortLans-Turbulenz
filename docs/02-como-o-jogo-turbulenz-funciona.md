# 02 — Como o jogo (família Turbulenz) funciona

Anatomia observada num APK nativo da família, no build de referência:

```text
APK (zip)
├── classes*.dex            Java da casca. So interessa para mapear o JNI.
├── lib/arm64-v8a/
│   ├── <lib principal>.so  engine + logica do jogo (2-3 MB neste caso)
│   ├── libopenal.so        audio da engine (resolvida p/ OpenAL do sistema)
│   └── outras .so de apoio (audio/VR/stub, conforme o titulo)
└── assets/
    ├── *.dls               graficos da engine (texturas/modelos)
    ├── cfg_*.txt           configuracao de modulos/telas (formato CZZ3)
    ├── fonts/ saves de UI  fontes em imagens fatiadas
    ├── sounds.txt          lista de efeitos .dwav
    └── *.mp3               faixas de musica + efeitos longos
```

## Inspeção antes de codar (obrigatória)

Rode `tools/inspect_apk.py` sobre a sua cópia e complete à mão:

```sh
python3 tools/inspect_apk.py seu-jogo.apk --symbols 20
readelf -h <lib-extraida> | grep Machine   # AArch64 esperado
```

Checklist de inspeção:

- [ ] ABI: existe `arm64-v8a`? É APK único ou split (`base` + `config`)?
- [ ] Lib principal: nome, tamanho, hash. Mudou de nome entre versões?
- [ ] Símbolos indefinidos: quantos, de quais famílias (GL, AL, libc, JNI)?
- [ ] Marcadores de engine nos símbolos/strings (ver `inspect_apk.py`).
- [ ] JNI: métodos nativos no DEX + `JNI_OnLoad` na `.so` (nomes exatos).
- [ ] Tabela de controles dentro da `.so` (função nome↔código), não no chute.
- [ ] Assets: formatos, tamanhos, onde o jogo grava save/prefs.

Veredito registrado antes de codar: **GO**, **GO-COM-RESSALVAS** ou
**NO-GO** (Unity/Unreal nativos, só 32-bit, Java/Kotlin puro sem `.so`,
DRM ou online obrigatório ficam fora do escopo deste loader).

## Assets CZZ3

Os `cfg_*.txt` do build de referência começam com `CZZ3` seguidos de
um DEFLATE cru. Descompactação que funcionou na inspeção:

```python
import zlib
texto = zlib.decompress(dados[15:], -15)  # procurar o offset que abre
```

Serve para ler a definição de telas/widgets (ids, sprites, posições)
sem executar o jogo. Não edite asset para “corrigir” o port: o jogo
roda na resolução e nos tamanhos com que foi feito.

## Persistência (prefs)

O jogo grava preferências nomeadas via `doGet/SetPreferencesString`.
No loader isso vira arquivos em `gamedata/save/prefs-<nome>.txt.txt`,
com conteúdo texto (base64 no build de referência) de linhas
`chave TIPO valor`. Opções como volume de música/efeitos moram aí —
save novo e save antigo podem se comportar diferente em volume.

## Módulos e música (método, não suposição)

No build de referência há módulos de menu principal, créditos,
seleção, opções, hi-score e corrida, cada um enfileirando sua música
na abertura/ativação. O menu principal **não tinha música de fundo no
original** (só um efeito curto) — confirmado executando o original.

Método para outro título:

1. Ache os chamadores de enfileirar música (`QueuePlay` e equivalentes).
2. Anote, por módulo: faixa, looping, fade/volume inicial.
3. Confira no original antes de chamar ausência de música de “bug”.

## O que muda entre jogos da mesma engine

Lib principal e seu nome, interface JNI, versão dos assets, tabela de
controles, módulos existentes, faixas e o formato de save. Por isso a
compatibilidade **não** se herda: este repo documenta o caminho, não
um passe universal.
