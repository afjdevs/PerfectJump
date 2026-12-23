# APK Android de avaliação

## Primeira execução oficial

O fluxo [Perfect Jump Android](../.github/workflows/build-android.yml) só responde a disparo manual. A seção 21 reserva a geração oficial ao proprietário após revisão. Não há gatilho de push, merge, publicação, envio à loja ou release.

1. Revise a [diferença de work](https://github.com/afjdevs/PerfectJump/compare/main...work). O [GitHub exige o workflow na branch padrão para workflow_dispatch](https://docs.github.com/en/actions/managing-workflow-runs/manually-running-a-workflow). Enquanto o arquivo estiver exclusivamente em work, a ausência de **Run workflow** é esperada. Após aprovação, a AFJ Devs pode incluir apenas o arquivo do workflow em main por revisão própria ou aprovar a integração da branch. Para compilar work basta que a definição também esteja em main.
2. Com acesso de escrita e Actions habilitado, abra [Actions](https://github.com/afjdevs/PerfectJump/actions), escolha **Perfect Jump Android → Run workflow**, selecione **work** e confirme. Confira o SHA do run. O checkout usa a revisão do evento, mesmo se a branch avançar.
3. Abra o run concluído e baixe os dois artefatos. Um contém PerfectJump-v1.0.0-debug.apk e seu arquivo .sha256. O outro contém build.txt, logs de importação, testes e exportação, manifesto, permissões, lista de arquivos e validação de assinatura. Retenção de 14 dias. Em caso de falha consulte os logs disponíveis. Artefatos de um repositório público podem ser baixados por terceiros com acesso de leitura. Não inclua chaves ou dados confidenciais.
4. Extraia o primeiro ZIP. Confira o hash e a assinatura, compare com os relatórios e instale em um dispositivo de testes ARM64 ou x86-64, Android 7/API 24 ou superior.

```bash
sha256sum -c PerfectJump-v1.0.0-debug.apk.sha256
apksigner verify --verbose --print-certs PerfectJump-v1.0.0-debug.apk
adb install PerfectJump-v1.0.0-debug.apk
```

O Godot gera uma chave de depuração no perfil isolado do runner. Cada runner novo pode assinar com outro certificado. Uma atualização sobre instalação com certificado diferente será rejeitada. A desinstalação apaga os dados locais, inclusive o histórico. Use aparelho ou perfil separado quando precisar preservar dados. A chave de produção ficará sob controle do proprietário. Não há segredos de assinatura no Git. O processo é reproduzível por revisão, mas assinaturas e timestamps podem mudar o hash entre builds.

## Reprodução local

Use Linux x86-64, Bash, Git, Python 3, curl, unzip, coreutils, Java 21 com keytool, Android command-line tools, platform-tools, SDK 36, Build Tools 36.1.0 e Godot 4.7.2 standard com os templates Android 4.7.2.stable. Exporte ANDROID_HOME e JAVA_HOME e configure esses dois caminhos nas preferências do editor. Aceite os termos do SDK no ambiente autorizado. Os caminhos de usuário seguem XDG. Os scripts de CI usam o SDK já licenciado do runner Ubuntu 24.04, instalam os pacotes faltantes e validam editor e templates por SHA-512. As ações são fixadas por commit. A imagem Ubuntu, platform-tools e a atualização corretiva do JDK 21 podem evoluir.

Em um checkout limpo, na raiz, execute

```bash
bash tools/sqlite.sh
bash tools/build.sh
```

O primeiro aceita também o caminho de addons.zip v4.9, confere SHA-256 e pré-carrega a extensão antes da importação inicial. O segundo requer revisão Git limpa, roda a suíte e o teste de morte do processo, exporta o preset Android, valida ZIP, alinhamento de 16 KiB, componentes nativos, avisos, identificação, orientação, ausência de INTERNET e BILLING, certificado e hash. O resultado fica em **build/PerfectJump-v1.0.0-debug.apk** e **build/reports/**. Falha em qualquer verificação bloqueia o upload do APK.

Para repetir as capturas, use uma sessão gráfica com OpenGL e execute o bloco abaixo. Os scripts usam bancos isolados, o renderer Compatibility e a saída build/. A saída Dummy não mede latência sonora.

```bash
mkdir -p build
touch build/.gdignore
godot --audio-driver Dummy -s tests/screens.gd
godot --audio-driver Dummy -s tests/frames.gd
godot --audio-driver Dummy -s tests/gallery.gd
godot --audio-driver Dummy -s tests/pedestals.gd
```
