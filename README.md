# SIDÉRION

A abertura exibe a introdução cinematográfica uma vez, antes do menu principal. **Jogar** abre a tela oficial com três opções de expedição. O projeto usa Godot 4.7, GDScript tipado, renderizador Compatibility e arte 2D em três quartos. O alvo Android é horizontal e funciona offline.

## Executar

Abra `project.godot` no Godot 4.7 (verificado com 4.7.2) e pressione **F5**. No menu, escolha **Jogar** para abrir Nova Jornada, Carregar Jornada e Selecionar Campanha.

Execute `world/empty_gameplay.tscn` com **F6** para inspecionar o fundo cinza e a câmera. A cena `world/training_ground.tscn` serve aos testes de movimento com **WASD**, setas ou joystick.

## Abertura cinematográfica

A cena `ui/loading/LoadingScreen.tscn` carrega o menu principal em segundo plano. A barra orbital percorre de 0% a 100% em cerca de oito segundos. Ela nunca avança além do progresso informado pelo Godot. A tela termina com o fade quando a órbita e o carregamento estiverem concluídos.

Para reutilizar a tela, configure **Target Scene** e **Context Resources** no Inspetor ou instancie a cena com **Auto Start** desativado e chame `begin(caminho_da_cena, recursos_de_contexto)` depois de adicioná-la à árvore. Use apenas as dependências necessárias para a área de chegada. Em caso de falha, a tela permanece aberta e permite tentar novamente.

Os recursos 2D estão em `art/loading/`. A arte orbital e o ícone adaptado foram produzidos para este projeto. O letreiro foi desenhado em SVG e os dois sons foram sintetizados. O ícone Android usa versões clássica e adaptativa.

## Menu principal

O carrossel contém **Jogar**, **Configurações** e **Créditos**. Navegue com um deslize vertical, a roda do mouse ou as setas do teclado. Um toque em outra opção a traz para o centro. Toque na opção central ou pressione Enter para abrir.

**Configurações** abre uma cena independente com cinco categorias. O contorno dourado segue a categoria ativa.

O fundo do menu principal é pixel art 2D e mantém o carrossel e a tipografia vetoriais. A trilha e os efeitos de navegação foram sintetizados. A licença da fonte Liberation Serif acompanha os arquivos em `art/menu/`.

## Tela Jogar

A cena `ui/play/PlayMenu.tscn` utiliza cartões interativos sobre um cenário 2D em pixel art com um astronauta diante das montanhas ao amanhecer. Navegue com deslize, setas ou roda do mouse. Toque em um cartão para emitir o sinal correspondente. As três telas de destino aguardam etapas próprias. **Voltar** retorna ao mesmo ponto do carrossel principal.

## Introdução cinematográfica

A cena `ui/intro/IntroCinematic.tscn` apresenta seis planos em cerca de 60 segundos. Ela é exibida após o carregamento quando a primeira exibição ainda está pendente. Completar ou pular a introdução libera o menu principal e grava `user://intro_seen.cfg`. Depois, **Jogar → Nova Jornada** permite revê-la. Use **Pausar**, **Retomar** ou **Pular**. No teclado, Espaço pausa e Escape pula. A trilha passa pelo barramento Música e pelos controles gerais do jogo.

O fim da cena emite `finished` para a futura interface da jornada. Quando aberta por **Nova Jornada**, a introdução retorna à tela Jogar. A cena também pode ser executada diretamente no editor. As artes e a trilha produzidas para a introdução estão em `art/intro/`, com recursos reaproveitados das telas de carregamento, menu e créditos.

Para incluir uma narração gravada, importe a faixa sincronizada com os 60 segundos e atribua o recurso ao campo **Narration** da raiz de `IntroCinematic.tscn`. A faixa usa o volume de Diálogos e acompanha a pausa e a retomada da música. A leitura dos textos na tela está disponível nesta versão.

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

Baixe o APK de teste na [pré-release mais recente](https://github.com/igorxs499-ops/Siderion/releases/tag/v0.3.8) para aparelhos ARM com Android 7.0 ou superior.

Para exportar localmente, instale os templates da mesma versão do Godot, o JDK e o Android SDK com Platform Tools e Build Tools 36.0.0. Configure os caminhos em **Editor → Editor Settings → Export → Android**. Crie a pasta `build/` e use **Project → Export → Android → Export With Debug**. A chave de depuração fica fora do repositório.

## Estrutura

| Caminho | Conteúdo |
| --- | --- |
| `world/` | Cena cinza com câmera e arena de teste |
| `ui/menu/`, `art/menu/` | Menu, carrossel, preferências, cenário e áudio |
| `ui/settings/`, `art/settings/`, `default_bus_layout.tres` | Configurações, preferências, arte orbital, ícones e barramentos de áudio |
| `tests/` | Testes da arena, do carregamento, do menu principal e das configurações |

## Retomar em outro chat

Abra o [repositório SIDÉRION](https://github.com/igorxs499-ops/Siderion) no GitHub conectado e use a branch `main`. Ela contém o projeto Godot completo na raiz. Leia [CONTINUIDADE.md](CONTINUIDADE.md) para ver o ponto atual, os caminhos principais e as verificações antes de continuar.

## Testes automatizados

```sh
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/stage_01.gd --fixed-fps 60
godot --headless --path . --script res://tests/loading_screen.gd --max-fps 120
godot --headless --path . --script res://tests/main_menu.gd
godot --headless --path . --script res://tests/settings_menu.gd
```

Desempenho e conforto do toque devem ser validados em aparelho físico.
