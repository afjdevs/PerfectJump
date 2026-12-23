# Relatório técnico e checklist de aceite

## Refinamento 01 · Perfect Jump 1.0.0

A base de comparação é [4f3ddfe](https://github.com/afjdevs/PerfectJump/commit/4f3ddfea62418d06dffa35a6df6417354af778ee). Os IDs 0–49 permanecem ocupados pelos mesmos modelos. A expansão usa os IDs 50–99. A [divisão por categoria](ARCHITECTURE.md) mantém 20 modelos em cada grupo. A revisão do trecho entre 78 e 88 segundos do vídeo orientou as proporções do tampo, da coluna e da base da Rotunda. Os demais pedestais variam a seção, o perfil e a disposição dos apoios.

### Pranchas e capturas

Cada célula de 260 × 260 pixels apresenta o ID e o nome da malha renderizada pelo Godot. Abra as imagens no tamanho original para inspecionar os detalhes.

- [50 novos modelos em Light](evidence/gallery-new.png) · [100 em Light](evidence/gallery-false.png) · [100 em Dark](evidence/gallery-true.png)
- Credits em [Light](evidence/credits.png) e [Dark](evidence/credits-dark.png) · Third-Party Licenses em [Light](evidence/licenses.png) e [Dark](evidence/licenses-dark.png)
- [Aviso do godot-sqlite](evidence/sqlite.png) e [versão escura](evidence/sqlite-dark.png) · [Privacy](evidence/privacy.png) · [Licença proprietária](evidence/license.png)

As capturas abaixo mostram o segundo pouso em rotas reproduzíveis. O teste escolhe as sementes e simula dois saltos por meio de Session. As plataformas anteriores ficam atrás do personagem. A câmera usa os parâmetros normais de jogo. As imagens são de desktop em 720 × 1280.

| Modelos anterior e atual | Semente | Captura |
| --- | --- | --- |
| 50 Rotunda · 51 Portico | 27424 | [Light](evidence/pedestal-50.png) |
| 52 Basalt · 53 Lantern | 11280 | [Dark](evidence/pedestal-52.png) |
| 54 Funnel · 55 Ziggurat | 30751 | [Light](evidence/pedestal-54.png) |
| 56 Cascade · 57 Cut gem | 8905 | [Dark](evidence/pedestal-56.png) |
| 58 Hourglass · 59 Cantilever | 13398 | [Light](evidence/pedestal-58.png) |

### APK e memória

| Build local de depuração | Bytes | MiB |
| --- | ---: | ---: |
| 4f3ddfe | 61.678.263 | 58,821 |
| 09d135f | 61.698.743 | 58,841 |

A diferença foi de 20.480 bytes (20 KiB, +0,0332%). Ambos arredondam para 58,8 MiB. Nenhuma dependência foi acrescentada. A listagem do APK não inclui a pasta de evidências nem os testes.

A suíte exercitou os 100 modelos em cache com uma superfície por malha. A soma dos dados descompactados dos vetores de malha consultados no teste foi de 3.098.144 bytes para os originais e 3.672.576 para os novos. A variação do contador estático no teste de catálogo foi de 3.009.152 bytes, com algumas malhas já carregadas na etapa anterior. São métricas diferentes e não devem ser somadas. O pico antes da etapa de interface foi de 37.745.178 bytes. A suíte ampliada abre inclusive o texto completo de dependências do motor nos dois temas e verifica a liberação do texto ao sair de cada aviso. O pico da suíte inteira inclui essa etapa.

## Escopo verificado

Referência de execução deste relatório em Git **09d135f2f34e903de5413795cba172d9fffb6361**. A revisão seguinte acrescenta documentação e evidências. O SHA correspondente a cada APK sai em build/reports/build.txt, evitando gravar no próprio commit um hash autorreferente. A seção 21 reserva a execução oficial do GitHub Actions ao proprietário.

Foi feita a leitura dos dois textos, das 24 páginas do PDF com inspeção visual, dos documentos de base e do vídeo de 152,09 s em sequências de quadros via FFmpeg. Na janela de 33,1 a 37,1 s a amostragem mais densa mostrou a rotação e a entrada do alvo. O projeto manteve anatomia, pontuação e interface próprias. Nenhum anexo foi versionado.

**Plataforma de teste** — Linux x86-64, Godot 4.7.2 stable ed1daf0bf, Compatibility com Mesa llvmpipe em display virtual e testes headless. Java 21, SDK 36, Build Tools 36.1.0, templates oficiais, godot-sqlite 4.9. Não havia aparelho listado no ADB nem emulador com aceleração disponível. A execução Android e a homologação de jogabilidade, desempenho e áudio em aparelho permanecem pendentes.

**Resultados** — [log da suíte](evidence/tests.log), [morte do processo](evidence/crash.log) e [build local](evidence/build.txt). Foram 3.198.812 verificações, zero falhas. A execução headless dessa suíte levou 7,017 s, com pico de 87.528.563 bytes no contador estático do Godot. São medições do processo de teste, sem equivalência direta com FPS, memória gráfica ou RAM total no Android.

- 100.000 saltos com os 100 IDs observados, posições descentralizadas, checagem de sobreposição, enquadramento, alcance, erros curto e longo, reposicionamento e pontuação. 49.750 para a esquerda e 50.250 para a direita, incluindo 1.000 passos forçados para cada lado no teste de repetição. Máximo de 14 plataformas mantidas. Variação do contador estático durante o percurso de 8.836 bytes. A geração normal não força sequências.
- Repetição de carga de 620 ms em passos simulados de 24, 30, 60, 90, 120 e 144 FPS. Mesmo destino, ápice e resolução válidos. Verificação de continuidade e zoom em 41 amostras por transição. Projeção testada em quatro proporções, capturas em [576×768](evidence/game-768-576.png), [432×768](evidence/game-768-432.png) e [432×960](evidence/game-960-432.png).
- 100 reaberturas do SQLite, alternando estado seguro e acerto pendente. Exercícios adicionais de derrota pendente, cancelamento, segundo dedo, abandono, gravação duplicada, migração 1→2, histórico com 27 resultados, paginação e preferências. Um processo Linux separado foi encerrado à força após registrar o salto e antes do commit de uma exclusão. A reabertura reverteu a exclusão incompleta e contabilizou a derrota uma vez.
- Validação geométrica das 600 combinações de modelo, tamanho e tema. A suíte verifica altura, alcance do centro, compressão e pousos internos, sobre a borda e externos. Nos tampos poligonais testa também cada vértice e ponto médio de aresta. Revisão visual das galerias [clara](evidence/gallery-false.png) e [escura](evidence/gallery-true.png). Os testes exercitam Route, Session, Archive, Stage, Catalog e a interface real. A inspeção visual individual em movimento no aparelho cabe à homologação.
- A amostra em tests/legacy-4f3ddfe.txt contém um estado serializado pela versão anterior, com 20 pontos e pouso descentralizado, e as assinaturas das 50 malhas originais. A suíte compara ID, nome, superfície e hash dos vetores de cada modelo. Insere o estado no SQLite, retoma com alvo 6, confere a igualdade dos campos exceto a revisão de catálogo, joga, salva e reabre com um novo ID.
- A interface foi exercitada com eventos de toque e com a notificação de retorno do Android simulada no desktop. Os textos exibidos foram comparados aos arquivos. A raiz LICENSE e os sete originais em third_party/licenses permanecem idênticos à base. A MIT de Piet Bronders & Jeroen De Geeter se refere ao [godot-sqlite](../third_party/README.md).
- Actionlint 1.7.12 e verificação de sintaxe Bash. Compilação local pelo script usado no workflow, com árvore Git limpa no início da execução e configurações de editor isoladas. ZIP, alinhamento 16 KiB, identidade, orientação, ARM64 e x86-64, bibliotecas SQLite, oito textos de licença, assinatura v2/v3 e SHA-256 conferidos. Manifesto sem INTERNET ou BILLING. Na implementação anterior, a primeira importação com carregamento tardio da extensão abortou no Linux. O pré-carregamento em tools/sqlite.sh resolveu essa falha em checkout novo. O aviso de ADB sem daemon não impediu exportação ou verificação.
- Nenhum workflow remoto foi disparado. Preparação de dependências do runner e upload de artefatos aguardam execução real. Siga [a primeira execução oficial](BUILD.md). Nenhuma chave privada, conta de serviço ou configuração de produção acompanha a entrega.

## Probabilidades

Semente 21991. Foram 200.000 sorteios por faixa, alternando os dois índices indicados, total de 1.200.000. Tolerância absoluta pré-definida de 0,5 ponto percentual por categoria, com zero ocorrências para categorias proibidas. Mesmo na maior variância, a tolerância excede quatro erros padrão. O último regime usa sorteio uniforme de três inteiros, sem arredondar percentuais.

| Índices | Esperado fácil / médio / difícil | Observado em contagens |
| --- | --- | --- |
| 1 e 10 | 100 / 0 / 0% | 200000 / 0 / 0 |
| 11 e 30 | 70 / 30 / 0% | 139967 / 60033 / 0 |
| 31 e 50 | 50 / 50 / 0% | 100270 / 99730 / 0 |
| 51 e 75 | 45 / 40 / 15% | 90075 / 79984 / 29941 |
| 76 e 99 | 40 / 35 / 25% | 79987 / 70204 / 49809 |
| 100 e 100000 | 1/3 cada | 66724 / 66778 / 66498 |

## Matriz de aceite

| ID | Evidência ou pendência |
| --- | --- |
| GP-01 | Entrada por duração, escolha automática de vetor e dedo ativo em Session |
| GP-02 | Destino idêntico nos seis passos de FPS simulados |
| GP-03 | Bordas, quinas, insuficiência e excesso na suíte |
| GP-04 | Posição efetiva preservada após reposicionamento e recuperação |
| GP-05 | 100 mil acertos de um ponto, todos os centros alcançáveis |
| GP-06 | Faixas validadas na tabela acima |
| GP-07 | Dois sentidos, sequências consecutivas e plano comum verificados |
| AR-01 | 100 malhas distintas, 20 por grupo, três tamanhos e dois temas |
| AR-02 | Galerias dos dois temas, identificação e acabamento sujeitos à revisão artística |
| AR-03 | [Mascote e paleta](evidence/color.png), azul inicial |
| AR-04 | [Carga](evidence/charge.png), [mortal](evidence/flight1.png) e amortecimento implementados |
| AR-05 | [Chegada](evidence/settle2.png), teste de posição dos anteriores durante a transição |
| AR-06 | Luz, sombra direcional e de contato nos dois temas, rever em GPU móvel |
| AR-07 | Logo editável no desenho da Home e quatro SVGs, inclusive monocromático conferido no APK |
| AU-01 | Três efeitos sintetizados, alternância e persistência verificadas, audição e latência pendentes |
| UI-01 | Câmera fixa e translação contínua em replay |
| UI-02 | Três blocos no quadro estável após o primeiro acerto, exceto transições |
| UI-03 | [Home inicial](evidence/home.png), [Home salva](evidence/saved.png), [créditos](evidence/credits.png) |
| UI-04 | [HUD](evidence/first.png), áreas de toque isoladas em teste, recortes Android pendentes |
| UI-05 | Tema e som compartilhados, nenhum impulso ao alternar |
| UI-06 | [Game Over](evidence/over.png) com novo recorde após queda, navegação implementada |
| UI-07 | Tutorial no primeiro uso e conclusão gravada no acerto |
| SV-01 | Snapshot com estado do gerador, geometria, pés, tempo e câmera |
| SV-02 | Reabertura com equivalência de estado e sem novo sorteio |
| SV-03 | Encerramento de processo com intenção de derrota pendente, recuperada uma vez |
| SV-04 | ID único, rollback, finalização e descarte confirmado testados |
| SV-05 | Histórico sem limite de linhas no produto, consulta dos dez últimos e páginas por cursor |
| SV-06 | [Estatísticas e troféu](evidence/stats.png), testes de totais e preferências |
| SV-07 | Migração e interrupção transacional em Linux |
| ON-01 | Contratos desabilitados e fila vazia, manifesto sem permissão de internet |
| ON-02 | Ranking inativo, sem pontuações inventadas |
| ON-03 | [Configuração e regras futuras](ONLINE.md), sem implantação |
| ON-04 | Partida e banco independentes de login ou SDK online |
| ON-05 | Autenticação, posição, App Check e sync reais adiados |
| PF-01 | Pendente medir a meta de 60 FPS em Android intermediário |
| PF-02 | Limite observado e medição estática no teste longo, perfil móvel pendente |
| PF-03 | Sem travamento nos cenários finais de desktop exercitados, sem SDK de anúncios |

## Roteiro para o proprietário

1. Depois de validar a assinatura, instalar em perfil de teste, entrar em modo avião e conferir ícone, orientação, gestos do sistema, recortes, cores, som e [avisos de licença](evidence/sqlite.png). Manter dados de teste separados de instalações assinadas por outra chave.
2. Testar toques perto de 0,6 s, erros nas duas bordas, repetição de direção, multitoque junto aos botões, queda e recorde. Comparar fluidez da mortal e leitura dos alvos menores. Alternar cor branca e preta em ambos os temas.
3. Interromper durante carga e voo, fechar e reabrir, conferir Continue, Save / Exit e confirmação de New Game. Finalizar pelo menos 11 partidas e conferir datas, troféus e paginação.
4. Em aparelho intermediário, medir tempo de quadro com profiler Android durante 20 minutos, incluindo aquecimento e primeira aparição dos modelos. Registrar modelo, GPU, Android, taxa de atualização, percentis de quadro, memória e latência de áudio. A meta de 60 FPS equivale a aproximadamente 16,7 ms por quadro.
