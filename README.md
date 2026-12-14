# SIDÉRION

[Baixar APK de teste v0.5.0](https://raw.githubusercontent.com/igorxs499-ops/Siderion/92aadf6f10fc4d3ec9b7463c12564710978075bb/Siderion-v0.5.0.apk) · [Como jogar](GAME_DESIGN_DOCUMENT.md) · [Limitações](KNOWN_ISSUES.md) · [Testes](TEST_REPORT.md)

A abertura leva ao menu principal. **Jogar** abre a tela oficial com três opções de expedição. O projeto usa Godot 4.7, GDScript tipado, renderizador Compatibility e arte 2D em três quartos. O alvo Android é horizontal e funciona offline.

## Executar

Abra `project.godot` no Godot 4.7 (verificado com 4.7.2) e pressione **F5**. No menu, escolha **Jogar** para abrir Nova Jornada, Carregar Jornada e Selecionar Campanha.

Execute `world/empty_gameplay.tscn` com **F6** para inspecionar o fundo cinza e a câmera. A cena `world/training_ground.tscn` serve aos testes de movimento com **WASD**, setas ou joystick.

## Abertura cinematográfica

A cena `ui/loading/LoadingScreen.tscn` prepara o menu no fluxo principal para evitar bloqueios na abertura. A barra orbital percorre de 0% a 100% em cerca de oito segundos. Ela nunca avança além do progresso informado pelo Godot. A tela termina com o fade quando a órbita e o carregamento estiverem concluídos.

Para reutilizar a tela, configure **Target Scene** e **Context Resources** no Inspetor ou instancie a cena com **Auto Start** desativado e chame `begin(caminho_da_cena, recursos_de_contexto)` depois de adicioná-la à árvore. Use apenas as dependências necessárias para a área de chegada. Em caso de falha, a tela permanece aberta e permite tentar novamente.

Os recursos 2D estão em `art/loading/`. A arte orbital e o ícone adaptado foram produzidos para este projeto. O letreiro foi desenhado em SVG e os dois sons foram sintetizados. O ícone Android usa versões clássica e adaptativa.

## Menu principal

O carrossel contém **Jogar**, **Configurações** e **Créditos**. Navegue com um deslize vertical, a roda do mouse ou as setas do teclado. Um toque em outra opção a traz para o centro. Toque na opção central ou pressione Enter para abrir.

**Configurações** abre uma cena independente com cinco categorias. O contorno dourado segue a categoria ativa.

O fundo do menu principal é pixel art 2D e mantém o carrossel e a tipografia vetoriais. A trilha e os efeitos de navegação foram sintetizados. A licença da fonte Liberation Serif acompanha os arquivos em `art/menu/`.

## Tela Jogar

A cena `ui/play/PlayMenu.tscn` utiliza cartões interativos sobre um cenário 2D em pixel art com um astronauta diante das montanhas ao amanhecer. Navegue com deslize, setas ou roda do mouse. **Nova Jornada** toca a introdução e segue para Identidade quando ela termina ou é pulada. **Carregar Jornada** recupera um espaço salvo. **Selecionar Campanha** define O Legado ou Horizonte livre para a próxima jornada. **Voltar** retorna ao mesmo ponto do carrossel principal.

## Nova Jornada — Identidade

A cena `ui/journey/NewJourneyMenu.tscn` abre a primeira etapa de Nova Jornada. Preencha os dois nomes, escolha a nacionalidade e o gênero. O documento se atualiza à medida que os campos são preenchidos. **Próximo** valida Identidade e abre Dificuldade. **Voltar** preserva o rascunho durante a navegação.

A busca offline inclui 249 países e territórios da ISO 3166-1 com nomes em português. As bandeiras vêm de Flag Icons 7.5.0. A licença MIT está em `art/identity/FLAG-ICONS-LICENSE.txt`. [Flag Icons](https://github.com/lipis/flag-icons/tree/v7.5.0)

## Nova Jornada — Dificuldade

Escolha **Explorador**, **Astronauta**, **Veterano** ou **Além do Limite**. Astronauta é a escolha padrão. A ilustração e as características planejadas mudam ao selecionar um nível. **Próximo** registra o identificador no rascunho atual e abre Seleção de Aparência. **Voltar** retorna a Identidade com os campos preenchidos. As descrições apresentam o desafio planejado para cada modo.

## Nova Jornada — Seleção de Aparência

Use as setas ou arraste horizontalmente sobre o personagem para percorrer os oito ângulos 2D. O gênero de Identidade define o modelo inicial. Trocar de modelo preserva o ângulo e atualiza o rascunho. **Pronto** confirma o modelo base e abre o painel de Cabelo. Confirme também o cabelo para liberar a etapa de Confirmação.

As poses são recortes com transparência das pranchas fornecidas para SIDÉRION. Os sprites usam quadros de 272 × 720 pixels, com a linha de apoio dos pés no limite inferior exclusivo y = 704. Cada modelo usa uma única textura com suas oito poses no APK, carregada ao entrar em Aparência. Arrastos rápidos apresentam as poses intermediárias em quadros sucessivos.

O painel de Cabelo contém os 50 itens de cada catálogo fornecido, em uma grade com toque e rolagem. O cabelo original dos dois modelos aceita edição de cor. Entre as opções ilustradas, **Buzz Cut** e **Careca**, no catálogo masculino, têm oito vistas próprias. Os outros itens aparecem indisponíveis. A cor pode ser escolhida por tonalidade, saturação e luminosidade ou digitada em RGB e hexadecimal. O **Pronto** do painel confirma a escolha temporária por modelo em `JourneyDraft`. **Próximo** abre a ficha final. **Confirmar** grava um novo slot e inicia a expedição.

## Introdução cinematográfica

A cena `ui/intro/IntroCinematic.tscn` apresenta seis planos em cerca de 60 segundos, com narração em português do Brasil. Ela toca ao escolher **Jogar → Nova Jornada**. Use **Pausar**, **Retomar** ou **Pular**. No teclado, Espaço pausa e Escape pula. Os volumes de Música e Diálogos podem ser ajustados separadamente.

O sinal `finished` abre a etapa de Identidade no fluxo de Nova Jornada. As artes e a trilha produzidas para a introdução estão em `art/intro/`, com recursos reaproveitados das telas de carregamento, menu e créditos.

A narração é uma faixa Ogg pré-renderizada localmente com Kokoro-82M e acompanha a pausa e a retomada da música. O APK leva somente o áudio final. A faixa pode ser substituída por uma gravação sincronizada no campo **Narration** da raiz de `IntroCinematic.tscn`. [Kokoro-82M, licença Apache 2.0](https://huggingface.co/hexgrad/Kokoro-82M)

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

A tradução completa em inglês, sombras configuráveis, reflexos e as opções gerais de legendas aparecem como indisponíveis até que seus sistemas estejam prontos.

## Android

Baixe o APK de teste na [pré-release mais recente](https://github.com/igorxs499-ops/Siderion/releases/tag/v0.5.0) para aparelhos ARM com Android 7.0 ou superior.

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

Use um perfil de dados de teste separado do seu perfil pessoal.

```sh
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/stage_01.gd --fixed-fps 60
godot --headless --path . --script res://tests/loading_screen.gd --max-fps 120
godot --headless --path . --script res://tests/main_menu.gd
godot --headless --path . --script res://tests/settings_menu.gd
godot --headless --path . --script res://tests/mission.gd
godot --headless --path . --script res://tests/expedition.gd --fixed-fps 60
```

Desempenho e conforto do toque devem ser validados em aparelho físico.
