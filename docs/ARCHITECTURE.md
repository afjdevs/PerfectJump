# Arquitetura e calibração inicial

O projeto usa uma cena de entrada, main.tscn. O controlador main.gd roteia foco, dedos, mouse, navegação e eventos. Os dados de uma rodada pertencem a Route. A malha e o desenho das telas não decidem o resultado.

## Mecânica

- **gameplay/balance.gd** concentra velocidade, domínio de carga, duração, amplitude, dimensões, pesos, câmera e paleta. **gameplay/session.gd** usa o relógio monotônico em microssegundos. Só o dedo que abriu a carga pode liberá-la. Um cancelamento cancela a carga. Som e tema usam áreas próprias. Save / Exit durante o voo fica pendente até a estabilização, salvo derrota.
- A carga de 0 a 1,36 s produz de 0 a 9,248 unidades a 6,8 unidades/s. O centro de uma plataforma a 4,25 unidades pede 625 ms. O arco de 0,52 s atinge 1,85 unidades no meio. A mortal usa uma volta completa no pivô do tronco. O pouso permanece onde ocorreu. A chegada do alvo leva 0,43 s, com contato em 80% desse tempo. Uma queda dura 0,56 s. A animação amostra o arco normalizado e o resultado usa o ponto final exato.
- **gameplay/footprint.gd** define semieixos e raio de canto da superfície. As quinas arredondadas, cápsulas e círculos usam a distância ao retângulo interno. Inclui-se a borda, com margem numérica de 0,000001 na distância quadrática normalizada. Frisos e relevos decorativos não ampliam a área de pouso. Os modelos 52, 53, 55 e 57 compartilham os vértices do tampo com o teste de semiplanos do polígono convexo. A tolerância no produto vetorial 2D é 0,000001. A compressão visual preserva X e Z.
- Os raios nominais de 1,12, 0,83 e 0,54 produzem, em alvos circulares, janelas de aproximadamente ±165, ±122 e ±79 ms. O jogador tem margem maior nos primeiros saltos. A escolha do modelo é uniforme entre 100 opções. A área efetiva também varia com o sentido de aproximação.

| Nível | Distância entre centros | Grande | Médio | Pequeno |
| --- | --- | --- | --- | --- |
| Fácil | 3,85–4,65 | 90% | 10% | 0% |
| Médio | 3,55–5,12 | 23% | 61% | 16% |
| Difícil | 3,25–5,54 | 4% | 20% | 76% |

**gameplay/route.gd** sorteia o nível por salto. A partir de 100 usa um inteiro uniforme de 0 a 2. Cada passo avança em −X ou −Z. O gerador verifica os raios circunscritos, o alcance da borda distante e as margens laterais nos três blocos relevantes. Faz até oito tentativas e reserva a distância 4 como alternativa. Mesmo o pior deslocamento entre cantos é limitado por 5,54 + 2 × 1,12 × √2 < 9,248. O rumo é sempre recalculado dos pés para o alvo.

## Cena e interface

**art/stage.gd** usa largura ortográfica 11,6, inclinação de 33° e azimute de 45° no jogo. O diorama de menu possui escala própria. A câmera interpola o centro do intervalo horizontal das últimas três plataformas e 32% da profundidade do próximo passo. A primeira composição contém dois objetos. A partir do primeiro pouso, anterior, atual e próximo ficam no quadro regular. Durante a entrada do alvo e o deslocamento podem aparecer menos. A cada acerto o vetor do alvo é subtraído de todos os elementos, inclusive do ponto de partida da câmera. A remoção só ocorre abaixo do limite inferior acrescido de nove unidades de profundidade. O tema altera fundo e luz, preservando escala. Luz principal a 48° de elevação, preenchimento difuso, sombra direcional e sombra suave de contato.

**art/catalog.gd** enumera os 100 modelos em dois grupos de 50. Cada categoria recebe dez modelos de cada grupo.

| Categoria | IDs originais | IDs novos | Total |
| --- | --- | --- | --- |
| Geometrias premium | 0–9 | 50–59 | 20 |
| Objetos domésticos | 10–19 | 60–69 | 20 |
| Alimentos | 20–29 | 70–79 | 20 |
| Escritório | 30–39 | 80–89 | 20 |
| Brinquedos e recreação | 40–49 | 90–99 | 20 |

**art/sculpt.gd** combina extrusões arredondadas, troncos de seção variável e detalhes coloridos em uma malha indexada por desenho, em cache. O material acetinado é compartilhado. **art/mascot.gd** usa partes articuladas, cor independente do jogo e pivôs para a mortal. **audio/cues.gd** sintetiza três WAV mono de 44,1 kHz em memória, somente uma vez. Não há trilha.

**ui/overlay.gd** desenha a interface, inclusive o logotipo em logo(). Os alvos de toque usam a mesma transformação do desenho, considerando a área segura Android. A navegação usa a Home como origem. **ui/notices.gd** carrega cada texto integral offline sob demanda e o libera ao sair. O rodapé AFJ Devs abre Credits. Third-Party Licenses abre a lista de sete avisos. A licença proprietária fica em Privacy → Perfect Jump License. Os ícones editáveis estão em art/*.svg.

## Persistência

**data/archive.gd** usa SQLite em user://jump.db com synchronous FULL e transações imediatas. As preferências em user://jump.cfg são gravadas primeiro em um temporário. O schema 2 inclui índice de histórico e fila futura. Versão posterior desconhecida ou erro de armazenamento interrompe a sessão e exibe aviso em vez de criar histórico fictício.

- Há um único slot ativo. A criação confirmada substitui o slot sem contabilizar a partida anterior. O snapshot binário contém identidade, pés, pontuação, tempo, foco, zoom, inclinação, blocos, área, tamanho, modelo, versões e estado do RNG. A revisão 2 do catálogo acrescenta os IDs 50–99 sem alterar os anteriores. O leitor mantém os blocos já sorteados, o alvo e o estado aleatório de uma partida da revisão 1. Depois da retomada, o próximo sorteio considera os 100 IDs. Uma partida salva com os novos modelos exige o aplicativo atualizado. Mudanças incompatíveis de catálogo ou calibração exigem migração.
- Antes do voo fica gravada a duração liberada. Na reabertura, um voo pendente é resolvido antes da Home. O acerto grava o próximo alvo já sorteado. A queda insere o ID único, atualiza totais e apaga o slot na mesma transação. A gravação recusa ressuscitar um ID já finalizado. Interrupção sem liberação cancela o gesto. A retomada pula o restante da animação e apresenta o quadro estável.
- O tempo acumula no gameplay ativo. A pausa normal grava o estado seguro. Em morte abrupta conta até a última gravação durável, sem tentar atribuir ao jogo o tempo que o processo ficou fechado. A primeira vitória de salto grava o tutorial mesmo que a rodada depois seja abandonada.
- O histórico usa a chave composta de instante UTC em microssegundos e ID decrescente. A tela consulta dez linhas por página com cursor, sem OFFSET crescente. As datas usam o deslocamento local observado na consulta. Inteiros de 64 bits, sem corte artificial. As estatísticas vêm de uma linha consolidada. Não há sincronização ou cópia automática Android.
