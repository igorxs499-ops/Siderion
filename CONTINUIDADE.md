# Continuidade de SIDÉRION

O repositório canônico é [igorxs499-ops/Siderion](https://github.com/igorxs499-ops/Siderion). Use a branch `main` como ponto de partida em outro chat. Verifique o commit remoto e o estado dos arquivos antes de trabalhar.

## Estado atual

A entrega `v0.5.0` integra a confirmação do perfil à campanha curta O Legado e ao modo Horizonte livre. Retome por [PROJECT_STATE.md](PROJECT_STATE.md), [TEST_REPORT.md](TEST_REPORT.md) e [KNOWN_ISSUES.md](KNOWN_ISSUES.md). A abertura prepara o menu no fluxo principal e os submenus são carregados quando acessados. [APK de teste](https://github.com/igorxs499-ops/Siderion/releases/tag/v0.5.0)

- Projeto Godot completo na raiz (`project.godot`). Use Godot 4.7, GDScript tipado, Compatibility, Android horizontal, 2D e modo offline.
- A abertura orbital em `ui/loading/LoadingScreen.tscn` leva ao menu principal. A entrada **JOGAR** abre `ui/play/PlayMenu.tscn` e **VOLTAR** preserva a seleção do carrossel. Configurações usa `ui/settings/SettingsMenu.tscn`.
- **CRÉDITOS** abre `ui/credits/CreditsMenu.tscn`. Os cinco itens provisórios são editáveis na própria cena. As animações ambientais usam recursos de `art/credits/` e respeitam a redução de movimento configurada pelo jogador.
- O carrossel tem **JOGAR**, **CONFIGURAÇÕES** e **CRÉDITOS**. Em Jogar, **Nova Jornada** abre `ui/intro/IntroCinematic.tscn`, que leva a `ui/journey/NewJourneyMenu.tscn` ao terminar ou ser pulada. Carregar Jornada acessa os slots locais. Selecionar Campanha permite definir o modo da próxima jornada.
- **Identidade** usa `IdentityStep.tscn` e guarda o rascunho em `JourneyDraft.gd`. Após a validação, `NewJourneyMenu` abre `DifficultyStep.tscn`. Dificuldade emite `difficulty_confirmed` com o identificador validado e abre a seleção do modelo base.
- `world/empty_gameplay.tscn` guarda o fundo cinza com a câmera anterior. `world/training_ground.tscn` é a arena técnica dos testes de movimento e colisão, executável pelo editor.

## Seleção de Aparência

`ui/journey/appearance/` contém a seleção dos modelos base e os controles de rotação 2D. Os 16 sprites ficam em `art/appearance/male/` e `art/appearance/female/`, com ângulos de `000.webp` até `315.webp` em passos de 45°. Cada quadro tem 272 × 720 pixels com transparência e termina na linha de apoio `y = 704` (limite inferior exclusivo). O sinal `base_model_confirmed` entrega o identificador do modelo ao confirmar o modelo.

O APK usa `male_atlas.webp` e `female_atlas.webp`. Cada textura tem quatro colunas e duas linhas na ordem dos ângulos, com os pixels dos quadros originais. Atualize a textura correspondente se editar algum quadro individual.

### Cabelo

`ui/journey/appearance/hair/` contém o painel, o catálogo, o controlador de cor e a composição 2D. Os IDs `male_01`–`male_50` e `female_01`–`female_50` correspondem à numeração dos dois ZIPs. Os próprios ZIPs contêm miniaturas, empacotadas no APK em duas texturas de catálogo. Não substitua as camadas direcionais com essas miniaturas.

A cor funciona nos cabelos originais com 16 máscaras. Buzz Cut (`male_01`) usa os oito PNGs de `SIDERION_BuzzCut_8_angulos.zip` alinhados ao modelo masculino em `male_buzz.webp`. O atlas `male_buzz_base.webp` retoca a pele exposta pela nova linha de cabelo. Careca (`male_50`) usa `male_scalp.webp`. Os demais 98 itens aguardam arte direcional. Cadastre cada novo penteado em `HairCatalog.gd` com texturas de camada e suas oito âncoras. O rascunho guarda modelo, ID, RGB, hexadecimal e confirmação de cada modelo. O sinal `hair_confirmed` é emitido ao clicar no **Pronto** do painel.

## Entrega e verificação

1. Leia o `README.md` e valide a etapa solicitada. Preserve sistemas aprovados e a independência de Lost Coast.
2. Abra ou importe `project.godot` com Godot 4.7. Os comandos de teste e o processo de exportação Android estão no README. O APK é uma compilação de teste assinada. Mantenha chaves e credenciais fora do repositório.
3. Depois de validar cada mudança autorizada, publique o projeto Godot completo no GitHub, atualize a `main` por avanço normal do histórico e registre aqui o estado da entrega. Se o histórico divergir, integre as mudanças existentes sem sobrescrevê-las.
4. Ao trocar de chat, compartilhe este repositório e a última versão verificada. Aguarde a próxima instrução do proprietário antes de avançar para outras etapas.
