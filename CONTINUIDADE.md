# Continuidade de SIDÉRION

O repositório canônico é [igorxs499-ops/Siderion](https://github.com/igorxs499-ops/Siderion). Use a branch `main` como ponto de partida em outro chat. Verifique o commit remoto e o estado dos arquivos antes de trabalhar.

## Estado atual

A entrega `v0.4.3` restaura a introdução em **Nova Jornada** e melhora a rotação dos modelos em **Seleção de Aparência**. [APK de teste](https://github.com/igorxs499-ops/Siderion/releases/tag/v0.4.3)

- Projeto Godot completo na raiz (`project.godot`). Use Godot 4.7, GDScript tipado, Compatibility, Android horizontal, 2D e modo offline.
- A abertura orbital em `ui/loading/LoadingScreen.tscn` leva ao menu principal. A entrada **JOGAR** abre `ui/play/PlayMenu.tscn` e **VOLTAR** preserva a seleção do carrossel. Configurações usa `ui/settings/SettingsMenu.tscn`.
- **CRÉDITOS** abre `ui/credits/CreditsMenu.tscn`. Os cinco itens provisórios são editáveis na própria cena. As animações ambientais usam recursos de `art/credits/` e respeitam a redução de movimento configurada pelo jogador.
- O carrossel tem **JOGAR**, **CONFIGURAÇÕES** e **CRÉDITOS**. Em Jogar, **Nova Jornada** abre `ui/intro/IntroCinematic.tscn`, que leva a `ui/journey/NewJourneyMenu.tscn` ao terminar ou ser pulada. Os destinos de Carregar Jornada e Selecionar Campanha aguardam suas etapas.
- **Identidade** usa `IdentityStep.tscn` e guarda o rascunho em `JourneyDraft.gd`. Após a validação, `NewJourneyMenu` abre `DifficultyStep.tscn`. Dificuldade emite `difficulty_confirmed` com o identificador validado e abre a seleção do modelo base.
- `world/empty_gameplay.tscn` guarda o fundo cinza com a câmera anterior. `world/training_ground.tscn` é a arena técnica dos testes de movimento e colisão, executável pelo editor.

## Seleção de Aparência

`ui/journey/appearance/` contém a seleção dos modelos base e os controles de rotação 2D. Os 16 sprites ficam em `art/appearance/male/` e `art/appearance/female/`, com ângulos de `000.webp` até `315.webp` em passos de 45°. Cada quadro tem 272 × 720 pixels com transparência e termina na linha de apoio `y = 704` (limite inferior exclusivo). O sinal `base_model_confirmed` entrega o identificador do modelo para a futura seção Anatomia.

O APK usa `male_atlas.webp` e `female_atlas.webp`. Cada textura tem quatro colunas e duas linhas na ordem dos ângulos, com os pixels dos quadros originais. Atualize a textura correspondente se editar algum quadro individual.

## Entrega e verificação

1. Leia o `README.md` e valide a etapa solicitada. Preserve sistemas aprovados e a independência de Lost Coast.
2. Abra ou importe `project.godot` com Godot 4.7. Os comandos de teste e o processo de exportação Android estão no README. O APK é uma compilação de teste assinada. Mantenha chaves e credenciais fora do repositório.
3. Depois de validar cada mudança autorizada, publique o projeto Godot completo no GitHub, atualize a `main` por avanço normal do histórico e registre aqui o estado da entrega. Se o histórico divergir, integre as mudanças existentes sem sobrescrevê-las.
4. Ao trocar de chat, compartilhe este repositório e a última versão verificada. Aguarde a próxima instrução do proprietário antes de avançar para outras etapas.
