# Perfect Jump

Jogo 3D de precisão da AFJ Devs para Android. Mantenha o dedo na tela para dosar o salto e solte para saltar. Cada pouso válido vale um ponto. O jogo funciona offline e está em inglês.

**1.0.0 • código 1 • com.afjdevs.perfectjump**  
Godot 4.7.2, GDScript, Compatibility, retrato. APK de depuração para avaliação interna. Sem anúncios, compras ou serviços online ativos.

[Compilar pelo GitHub Actions](docs/BUILD.md) · [Arquitetura e calibração](docs/ARCHITECTURE.md) · [Testes e aceite](docs/VALIDATION.md) · [Serviços futuros](docs/ONLINE.md)

![Home em desktop](docs/evidence/home.png) ![Partida em desktop](docs/evidence/game-768-432.png)

## Refinamento 01

O catálogo contém 100 plataformas originais, 20 por categoria. Veja as pranchas dos [50 novos modelos](docs/evidence/gallery-new.png) e dos 100 modelos em [Light](docs/evidence/gallery-false.png) e [Dark](docs/evidence/gallery-true.png). O [relatório de validação](docs/VALIDATION.md) inclui as capturas de jogo, os testes de compatibilidade e a comparação dos APKs.

## Executar em Linux x86-64

Com Godot 4.7.2 no PATH, execute na raiz do checkout de work os comandos abaixo. O primeiro baixa a extensão SQLite da release verificada.

```bash
bash tools/sqlite.sh
godot --headless --import
godot --headless -s tests/suite.gd
godot
```

Use o mouse para simular um toque no desktop. Os dados ficam no diretório de usuário do Godot. A compilação Android e o teste de encerramento abrupto usam os scripts em tools/. O workflow manual gera relatórios associados ao SHA selecionado. A promoção de work para main e a publicação comercial dependem da AFJ Devs.

## Direitos autorais

© 2026 AFJ Devs. Todos os direitos reservados. Perfect Jump é [software proprietário](LICENSE). A visibilidade pública do repositório não concede permissões adicionais de reprodução, modificação, distribuição ou comercialização. As [licenças de terceiros](third_party/README.md) abrangem apenas os componentes identificados. Acesse os avisos em **AFJ Devs → Credits → Third-Party Licenses**. A licença proprietária fica em **Privacy → Perfect Jump License**.

As instruções originais de desenvolvimento continuam em [AGENTS.md](AGENTS.md), [ordem de execução](docs/CODEX_EXECUTION.md) e [manifesto das referências](docs/REFERENCES.md). O PDF e o vídeo externos não integram este repositório.
