# Verificação • 0.5.0

Godot 4.7.2 estável, Compatibility, Linux. Os seis scripts terminaram com código 0 em diretórios de dados isolados.

| Teste | Alcance |
| --- | --- |
| tests/loading_screen.gd | Progresso orbital, carregamento e transição |
| tests/main_menu.gd | Gestos, introdução narrada, formulários, seleção, cor, retorno e abertura dos painéis de jornada |
| tests/settings_menu.gd | Preferências, toque, rolagem, áudio, vídeo e persistência |
| tests/stage_01.gd | Entrada, movimentação, câmera e colisões na cena de teste |
| tests/mission.gd | Lógica dos 30 objetivos nos quatro níveis, carga, traje, nomenclatura, recuperação após corrupção e enumeração sequencial de 49.168 destinos com amostragem de repetibilidade |
| tests/expedition.gd | Confirmação, caminhada assistida, toques simulados nas interações, decisões e início das viagens, cancelamento, reabertura do diálogo de chegada, desfecho, menu e retomada |

Os testes aceleram viagens e chamam algumas operações diretamente, incluindo reabastecimento, compra e abertura do diário de rotas. O teste de regras muda salas diretamente. A segunda suíte percorre os caminhos com o controlador do jogador. A revisão visual em Mesa por software incluiu a confirmação, a Terra, o diário, a Lua e uma rota. O aviso de recursos de áudio ao sair foi corrigido aguardando a liberação do som antes de encerrar.

## Pacote

Android debug 24, ARMv7 e ARM64, orientação horizontal, somente permissão de vibração. Assinatura aprovada pelo apksigner com o certificado da versão 0.4.6. Alinhamento validado com zipalign -c -P 16 4. Abertura dos recursos extraídos no Godot de desktop passou de 12% e chegou ao menu em 8,36 s. A suíte de expedição também passou sobre os scripts empacotados. Não houve execução nativa em Android. A conexão ao ADB não estava disponível.

[APK de teste](https://raw.githubusercontent.com/igorxs499-ops/Siderion/92aadf6f10fc4d3ec9b7463c12564710978075bb/Siderion-v0.5.0.apk) baixado do GitHub e comparado byte a byte com a compilação local. SHA-256 `b202afdc95bcf816bf1e0d8e6871a6aef940bc4fdcc1ebb98ad530c1358f0e30`.
