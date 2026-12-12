# SIDÉRION — Etapa 02

A abertura leva ao menu principal. **Jogar** abre a tela oficial com três opções de expedição. O projeto usa Godot 4.7, GDScript tipado, renderizador Compatibility e arte 2D em três quartos. O alvo Android é horizontal e funciona offline.

## Executar

1. Abra `project.godot` no Godot 4.7 (verificado com 4.7.2) e pressione **F5**. No menu, escolha **Jogar** para abrir Nova Jornada, Carregar Jornada e Selecionar Campanha.
2. Para revisar o cenário anterior separadamente, abra `earth/space_center.tscn` e pressione **F6**. Use **WASD** ou **setas** nessa cena. No Android, use o joystick inferior esquerdo. No computador, o joystick também responde ao mouse.
3. Contorne o balcão e siga para o corredor central, que conecta o controle de missões, o laboratório, o centro de treinamento, os alojamentos e o refeitório.
4. Siga as marcas no chão para atravessar a porta sul da recepção. No campus, siga as vias para o estacionamento, o jardim, o portão de segurança, o hangar e a plataforma de lançamento. As entradas dos edifícios funcionam ao caminhar sobre o limiar.

A arena da etapa anterior continua disponível em `world/training_ground.tscn`. Abra a cena e pressione **F6**. No Centro Espacial, o zoom aprovado de 1,25× fica em **Base Zoom**, no nó **Player → Camera** de `earth/space_center.tscn`.

## Abertura cinematográfica

A cena `ui/loading/LoadingScreen.tscn` carrega o menu principal em segundo plano. A barra orbital percorre de 0% a 100% em cerca de oito segundos. Ela nunca avança além do progresso informado pelo Godot. A tela termina com o fade quando a órbita e o carregamento estiverem concluídos.

Para reutilizar a tela, configure **Target Scene** e **Context Resources** no Inspetor ou instancie a cena com **Auto Start** desativado e chame `begin(caminho_da_cena, recursos_de_contexto)` depois de adicioná-la à árvore. Use apenas as dependências necessárias para a área de chegada. Em caso de falha, a tela permanece aberta e permite tentar novamente.

Os recursos 2D estão em `art/loading/`. A arte orbital e o ícone adaptado foram produzidos para este projeto. O letreiro e a nave foram desenhados em SVG e os dois sons foram sintetizados. O ícone Android usa versões clássica e adaptativa.

## Menu principal

Navegue com um deslize vertical, a roda do mouse ou as setas do teclado. Um toque em outra opção a traz para o centro. Toque na opção central ou pressione Enter para abrir. **Continuar** aparece desabilitado enquanto SIDÉRION não possui um sistema de salvamento.

**Configurações** abre a cena independente com cinco categorias. O contorno dourado segue a categoria ativa e a nave desaparece no trecho da órbita atrás da Terra. **Créditos** e **Sair** estão disponíveis no mesmo carrossel.

O fundo do menu principal é pixel art 2D e mantém o carrossel e a tipografia vetoriais. O sprite da nave é uma camada independente. A trilha e os efeitos de navegação foram sintetizados. A licença da fonte Liberation Serif acompanha os arquivos em `art/menu/`.

## Tela Jogar

A cena `ui/play/PlayMenu.tscn` utiliza cartões interativos e um cenário 2D em pixel art. Navegue com deslize, setas ou roda do mouse. Toque em um cartão para emitir o sinal correspondente. As três telas de destino aguardam etapas próprias. **Voltar** retorna ao mesmo ponto do carrossel principal.

## Créditos

A cena `ui/credits/CreditsMenu.tscn` apresenta cinco atribuições provisórias, editáveis em **Entries** no Inspetor. A lista avança lentamente e pode ser movida com o dedo, a roda do mouse ou as setas. O toque sobre os créditos pausa a rolagem automática. **Voltar** preserva a seleção do carrossel.

O cenário 2D em pixel art, a textura de nuvens e os ornamentos estão em `art/credits/`. A cena respeita as preferências de redução de movimento e de iluminação dos menus.

## Configurações

As preferências são aplicadas durante o ajuste e gravadas automaticamente em `user://settings.cfg` pelo `SettingsManager`. Arrastar um controle não gera uma gravação por quadro. A versão do arquivo é validada e as preferências anteriores de volume e FPS são migradas quando disponíveis. O comando **Restaurar padrões** pede confirmação.

- **Geral:** cinco limites de FPS, modo de janela em desktop e vibração em Android com suporte a motor háptico. O modo de tela Android é fixo.
- **Gráficos:** predefinições para o cenário orbital, escala real do fundo em SubViewport de 50% a 100%, partículas, halo atmosférico, brilho, movimento dos menus e contador de FPS nesta tela. A interface fica na resolução nativa.
- **Áudio:** volume geral, música, efeitos, ambiente, interface e mudo. Os barramentos são separados.
- **Controles:** tamanho, opacidade, sensibilidade, zona morta, joystick fixo ou dinâmico, deslocamentos, lado e força háptica. A prévia usa o joystick existente. A movimentação continua em oito direções.
- **Acessibilidade:** textos, espaçamento dos controles, contraste, redução de movimentos e brilhos, e indicações textuais na tela de configurações.

A tradução completa em inglês, salvamento automático, iluminação dinâmica, sombras configuráveis, reflexos, diálogos e legendas aparecem como indisponíveis até que seus sistemas estejam prontos.

## Android

Baixe o APK de teste na [pré-release mais recente](https://github.com/igorxs499-ops/Siderion/releases/tag/v0.3.4) para aparelhos ARM com Android 7.0 ou superior.

Para exportar localmente, instale os templates da mesma versão do Godot, o JDK e o Android SDK com Platform Tools e Build Tools 36.0.0. Configure os caminhos em **Editor → Editor Settings → Export → Android**. Crie a pasta `build/` e use **Project → Export → Android → Export With Debug**. A chave de depuração fica fora do repositório.

## Estrutura

| Caminho | Conteúdo |
| --- | --- |
| `earth/space_center.*` | Entrada da campanha, montagem de áreas e transição a pé |
| `earth/areas/` | Plantas do edifício principal, campus e hangar |
| `earth/rooms/` | Cenas das seis salas do edifício |
| `earth/components/` | Mobiliário, instalações, paredes, piso em TileMapLayer e pontos de transição |
| `art/earth/` | Azulejos, sprites e iluminação ambiente 2D |
| `ui/menu/`, `art/menu/` | Menu, carrossel, preferências, cenário e áudio |
| `ui/settings/`, `art/settings/`, `default_bus_layout.tres` | Configurações, preferências, arte orbital, ícones e barramentos de áudio |
| `tests/` | Integração da arena e rotas jogáveis do Centro Espacial |

Cada área tem seu próprio piso, camada de profundidade, limites de câmera, portais e pontos de chegada. As três plantas são autorais e os objetos compartilham texturas. Durante a troca, a área anterior sai da árvore e o jogador e a interface são mantidos.

## Retomar em outro chat

Abra o [repositório SIDÉRION](https://github.com/igorxs499-ops/Siderion) no GitHub conectado e use a branch `main`. Ela contém o projeto Godot completo na raiz. Leia [CONTINUIDADE.md](CONTINUIDADE.md) para ver o ponto atual, os caminhos principais e as verificações antes de continuar.

## Testes automatizados

```sh
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/stage_01.gd --fixed-fps 60
godot --headless --path . --script res://tests/stage_02.gd --fixed-fps 60
godot --headless --path . --script res://tests/loading_screen.gd --max-fps 120
godot --headless --path . --script res://tests/main_menu.gd
godot --headless --path . --script res://tests/settings_menu.gd
```

O teste da Etapa 02 percorre as salas e instalações pelas entradas, verifica as transições nos dois sentidos, os limites da câmera e a colisão de parede. Desempenho e conforto do toque devem ser validados em aparelho físico.
