# Continuidade de SIDÉRION

O repositório canônico é [igorxs499-ops/Siderion](https://github.com/igorxs499-ops/Siderion). Use a branch `main` como ponto de partida em outro chat. Verifique o commit remoto e o estado dos arquivos antes de trabalhar.

## Estado atual

A entrega `v0.3.8` exibe a introdução 2D na primeira abertura, corrige a retomada ao voltar ao aplicativo e traz uma trilha mais baixa. O canal de Diálogos da introdução está preparado para uma faixa de narração humana. [APK de teste](https://github.com/igorxs499-ops/Siderion/releases/tag/v0.3.8)

- Projeto Godot completo na raiz (`project.godot`). Use Godot 4.7, GDScript tipado, Compatibility, Android horizontal, 2D e modo offline.
- A abertura orbital em `ui/loading/LoadingScreen.tscn` leva ao menu principal. A entrada **JOGAR** abre `ui/play/PlayMenu.tscn` e **VOLTAR** preserva a seleção do carrossel. Configurações usa `ui/settings/SettingsMenu.tscn`.
- **CRÉDITOS** abre `ui/credits/CreditsMenu.tscn`. Os cinco itens provisórios são editáveis na própria cena. As animações ambientais usam recursos de `art/credits/` e respeitam a redução de movimento configurada pelo jogador.
- O carrossel tem **JOGAR**, **CONFIGURAÇÕES** e **CRÉDITOS**. Os cartões de Jogar emitem `new_journey_requested`, `load_journey_requested` e `campaign_selection_requested`. As interfaces de destino aguardam instruções do proprietário.
- Ao concluir o carregamento, a introdução aparece enquanto `user://intro_seen.cfg` não registra uma exibição concluída ou pulada. **Nova Jornada** abre a mesma cena sob demanda e retorna à tela Jogar ao terminar. A cena dura cerca de um minuto, permite pausar ou pular e emite `finished`.
- `world/empty_gameplay.tscn` guarda o fundo cinza com a câmera anterior. `world/training_ground.tscn` é a arena técnica dos testes de movimento e colisão, executável pelo editor.

## Entrega e verificação

1. Leia o `README.md` e valide a etapa solicitada. Preserve sistemas aprovados e a independência de Lost Coast.
2. Abra ou importe `project.godot` com Godot 4.7. Os comandos de teste e o processo de exportação Android estão no README. O APK é uma compilação de teste assinada. Mantenha chaves e credenciais fora do repositório.
3. Depois de validar cada mudança autorizada, publique o projeto Godot completo no GitHub, atualize a `main` por avanço normal do histórico e registre aqui o estado da entrega. Se o histórico divergir, integre as mudanças existentes sem sobrescrevê-las.
4. Ao trocar de chat, compartilhe este repositório e a última versão verificada. Aguarde a próxima instrução do proprietário antes de avançar para outras etapas.
