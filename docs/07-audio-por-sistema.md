# 07 — Áudio por sistema: Knulli × ArkOS

O mesmo pacote comporta-se diferente porque **quem mistura o áudio
muda** entre os firmwares. Sintoma igual (“sem música”) tem causas
opostas nos dois mundos.

## Sintoma que separa as causas

| O que se ouve | Leitura |
|---|---|
| Efeitos do jogo tocam, música não | A engine abriu o dispositivo; a **segunda** abertura (BGM do loader, no mesmo processo) foi negada |
| Nada toca (nem efeito) | Dispositivo/driver/sistema — não é o BGM |
| Efeito e música tocam, mas a música some em segundos | Buffer curto do BGM (doc 06), não é o sistema |

## Knulli (RG35XX Plus, confirmado)

PipeWire presente no firmware. As duas aberturas de dispositivo
(engine + BGM) funcionam e o log não traz erro `[ALSOFT]`. É o
comportamento de referência deste repo — não force ALSA/dmix aqui.

## ArkOS / dArkOS (R36S, observado em log)

Na sessão do port não há PipeWire útil nem servidor Pulse acessível
(o cliente chega a falhar ao criar `/run/user/1000/pulse`). A engine
abre o ALSA primeiro (SFX toca); a abertura do BGM em seguida falha:

```text
[ALSOFT] (EE) Failed to create PipeWire event context
Failed to create secure directory (/run/user/1000//pulse): ...
[bgm] alcOpenDevice failed; BGM silent
```

Tentar drivers na ordem `pipewire,pulse,alsa` **não basta** se o
ambiente já trouxer preset do sistema ou se o ALSA direto for
exclusivo: o preset vence a tentativa ingênua, e o `hw` direto não
aceita a segunda abertura.

## Correção no launcher (estado atual)

Se **não** houver socket PipeWire (`/run/user/*/pipewire-0` e
equivalentes), o launcher do pacote:

1. força `ALSOFT_DRIVERS=alsa` (sobrescreve preset, não usa `:-`);
2. detecta a placa de áudio em `/proc/asound/cards`
   (no R36S, a placa `rk817`; fallback: primeira placa);
3. gera um `.asound.conf` local com `default → plug → dmix` na placa
   detectada e exporta `ALSA_CONFIG_PATH` apontando para ele;
4. registra no log do pacote: `YUKIBITS AUDIO: alsa/dmix CARD=<n> ...`.

Com dmix, engine e BGM dividem o mesmo plugin de mistura: a segunda
abertura deixa de brigar pelo hardware. Se houver PipeWire, o caminho
continua o de cima, sem tocar em ALSA.

**Estado:** preparado e revisado (detecção de placa testada com
`/proc/asound/cards` sintético), mas **ainda sem confirmação no
aparelho R36S**. A confirmação é a linha `YUKIBITS AUDIO:` no log
seguida de `[bgm] play` sem `alcOpenDevice failed`. Sem essa linha,
o teste rodou launcher antigo ou a extração não sobrescreveu
o `.sh` da raiz de `ports/`.


## Atualizacao 27/12/2026 — sessões reais num R36S (ArkOS4Clone)

Quatro sessões completas no mesmo aparelho, launcher **sem** nenhuma
configuracao de audio:

| sessao | alcOpenDevice failed | plays de BGM |
|---|---|---|
| 1 | 0 | 5 |
| 2 | 0 | 8 |
| 3 | 0 | 2 |
| 4 | 9 (`Device or resource busy` em `default`) | 0 |

Ou seja: o dmix padrao do firmware (`~/.asoundrc` -> `dmixer` ->
`hw:0,0`, 44100 Hz) funciona na maioria das aberturas e falha em
rajada quando o `hw:0,0` esta preso por outro dono no inicio da
sessao. Falha intermitente, nao ausencia total de driver.

Launcher v9 (atual): nao sobrescreve o `.asoundrc` do dono. Se ele ja
contem dmix, usa-o como esta (so forca `ALSOFT_DRIVERS=alsa`); o dmix
gerado pelo pacote so entra quando nao ha config util do usuario.
A linha `YUKIBITS AUDIO: ... HOME=...` no log confirma o caminho e
o usuario efetivo da sessao.


### Freeze por flood (27/12/2026, R36S)

Sessao com config gerada apontando para placa inexistente
(`Invalid CTL hw:0` / `Unknown slave PCM hw:0,0`) deixou o OpenAL
sem contexto. O BGM seguiu chamando `alGetError` em loop e o log
verboso (`ALSOFT_LOGLEVEL=3`) transformou isso num flood de ~100 mil
linhas (~8 MB) — o sintoma relatado foi "jogo travou".

Correcoes: nunca exportar `ALSA_CONFIG_PATH` com placa nao validada;
log verboso desligado por padrao; sem dmix legivel, cair para driver
`null` (jogo roda mudo em vez de inundar o log).


### Sessões com config copiado (27/12/2026, R36S ArkOS4Clone)

Com `ALSA_CONFIG_PATH` apontando para a copia do
`.asoundrcfords` do dono, o SoundPlayer morre ja na inicializacao
(`Invalid CTL hw:0` / `Unknown slave PCM hw:0,0`, `DOPPLER=0`):
a placa `hw:0,0` nao existe neste contexto de execucao, embora
o mesmo texto funcione na sessao de terminal do sistema.
Correcao v11: nunca reutilizar config copiado/gereado sem validar
a placa em `/proc/asound/cards` + `/dev/snd/controlC<n>`; sem dmix
do usuario legivel, solucoes sao dmix gerado validado ou padrao do
sistema. O launcher despeja `/proc/asound/cards` e `/dev/snd` no
log do pacote para a proxima sessao ser prova, nao palpite.

## Diagnóstico em 4 passos (quando o dmix não resolver)

1. O log tem `YUKIBITS AUDIO:`? Qual caminho (pipewire × alsa/dmix) e qual CARD?
2. O erro mudou? (`Device or resource busy` = exclusividade restou;
   `No such device` = placa errada; erro de formato = slave dmix).
3. SFX continua tocando com o dmix ligado? (Se não, o `hw:` do slave
   está na placa errada — HDMI em vez do codec.)
4. Rode no Termux com `ALSOFT_DRIVERS=null` só para provar que o
   decode/enfileiramento estão sãos; driver nulo não prova aparelho.

## Cuidados

- `ALSA_CONFIG_PATH` vale só para o processo do jogo — é o objetivo.
  Não escreva em `/etc/asound.conf` do sistema.
- Não fixe número de placa no pacote: a ordem das placas muda entre
  firmwares; detecte pelo nome (`rk817` no R36S) com fallback.
- Log verboso do OpenAL (`ALSOFT_LOGLEVEL=3`) ajuda um round, mas
  polui o log normal — volte ao padrão depois do diagnóstico.
