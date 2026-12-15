# 17 — Perguntas frequentes

**Outro APK, mais novo, do mesmo jogo funciona?**
Só inspecionando: se a lib principal manteve nome/ABI/JNI e os assets
seguem os mesmos formatos, o adaptador tende a servir. Se qualquer um
mudou, é outro port. Use `tools/inspect_apk.py` antes de testar
no aparelho.

**Outro jogo da mesma engine funciona com este loader?**
O núcleo ajuda, o adaptador não se herda: JNI, tabela de controles,
módulos de música e identidade de gamepad são por jogo (docs 02/05/06).
Sem exceção registrada até agora.

**O menu principal não tem música. É bug?**
No build de referência, não: o original também é mudo no menu (só um
efeito curto de abertura). Música existe por módulo — créditos,
seleção, corrida, hi-score. Confira no original antes de “corrigir”.

**A música toca uns segundos e some.**
Buffer curto do BGM (doc 06) ou fim da faixa sem loop. Confira no log
se há `play` da faixa seguinte e quanto tempo se ouviu.

**No R36S os efeitos tocam, a música não.**
Padrão `alcOpenDevice failed`: a engine abriu o dispositivo e a
abertura do BGM foi negada. Aplique o launcher dmix (doc 07) e cobre
a linha `YUKIBITS AUDIO:` no próximo log.

**No R36S continua tudo mudo.**
Aí não é o BGM: é dispositivo/driver do sistema. O log de áudio
verboso do doc 07 separa as hipóteses.

**O menu pula uma opção por aperto.**
Botão + eixo juntos no mesmo D-pad (doc 05). Um caminho só por
direção; no pacote, `up/down/left/right = -1` com síntese de eixos.

**Controle continua ruim mesmo reconhecido como Xbox.**
Identidade registrada ≠ sensação igual a um stick real. Em aparelho
sem analógico o eixo é digital (liga/desliga); rampa de eixo é outro
trabalho, medido no log — não prometa sem testar.

**Posso mandar meu `input-calibrated.txt` junto no zip?**
Não. Ele é do seu aparelho/firmware. Sem ele, o mapeador do loader
calibra os botões do aparelho de quem instalou na primeira abertura.

**Posso publicar o pacote num catálogo de ports?**
Este material é de uso pessoal sobre a sua cópia do jogo. Não
redistribua o jogo; se compartilhar o pacote do loader, mantenha
só créditos essenciais (YUKI BITS, jogo original, ferramentas).

**O núcleo C do loader de referência está neste repo?**
Não. Estão aqui os patches documentados sobre aquele build, o
esqueleto de pacote e o método completo. Para um título novo,
reúna um núcleo equivalente e escreva o adaptador dele (doc 11).
