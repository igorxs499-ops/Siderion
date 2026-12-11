# SIDÉRION — Etapa 02

O Centro Espacial Terrestre é o primeiro ambiente da campanha. O projeto usa Godot 4.7, GDScript tipado, renderizador Compatibility e arte 2D em três quartos. O alvo Android é horizontal e funciona offline.

## Jogar e explorar

1. Abra `project.godot` no Godot 4.7 (verificado com 4.7.2) e pressione **F5**. Você começa na **recepção principal**.
2. Use **WASD** ou **setas**. No Android, use o joystick inferior esquerdo. No computador, o joystick também responde ao mouse.
3. Contorne o balcão e siga para o corredor central, que conecta o controle de missões, o laboratório, o centro de treinamento, os alojamentos e o refeitório.
4. Siga as marcas no chão para atravessar a porta sul da recepção. No campus, siga as vias para o estacionamento, o jardim, o portão de segurança, o hangar e a plataforma de lançamento. As entradas dos edifícios funcionam ao caminhar sobre o limiar.

A arena da etapa anterior continua disponível em `world/training_ground.tscn`. Abra a cena e pressione **F6**. No Centro Espacial, o zoom aprovado de 1,25× fica em **Base Zoom**, no nó **Player → Camera** de `earth/space_center.tscn`.

## Abertura cinematográfica

A cena `ui/loading/LoadingScreen.tscn` carrega o Centro Espacial e os recursos da recepção em segundo plano. A porcentagem agrega o progresso real informado pelo Godot para os dois pedidos e chega a 100% quando ambos estão prontos. A revelação dura cerca de 2,8 segundos e mantém o letreiro legível antes do fade. Se a cena carregar mais rápido, a barra mostra 100% enquanto a abertura termina. Se demorar mais, a cena orbital continua animada até o destino ficar pronto.

Para reutilizar a tela, configure **Target Scene** e **Context Resources** no Inspetor ou instancie a cena com **Auto Start** desativado e chame `begin(caminho_da_cena, recursos_de_contexto)` depois de adicioná-la à árvore. Use apenas as dependências necessárias para a área de chegada. Em caso de falha, a tela permanece aberta e permite tentar novamente.

Os recursos 2D estão em `art/loading/`. A arte orbital e o ícone adaptado foram produzidos para este projeto. O letreiro e a nave foram desenhados em SVG e os dois sons foram sintetizados. O ícone Android usa versões clássica e adaptativa.

## Android

Baixe o APK de teste na [pré-release mais recente](https://github.com/igorxs499-ops/Siderion/releases/tag/v0.2.2) para aparelhos ARM com Android 7.0 ou superior.

Para exportar localmente, instale os templates da mesma versão do Godot, o JDK e o Android SDK com Platform Tools e Build Tools 36.0.0. Configure os caminhos em **Editor → Editor Settings → Export → Android**. Crie a pasta `build/` e use **Project → Export → Android → Export With Debug**. A chave de depuração fica fora do repositório.

## Estrutura

| Caminho | Conteúdo |
| --- | --- |
| `earth/space_center.*` | Entrada da campanha, montagem de áreas e transição a pé |
| `earth/areas/` | Plantas do edifício principal, campus e hangar |
| `earth/rooms/` | Cenas das seis salas do edifício |
| `earth/components/` | Mobiliário, instalações, paredes, piso em TileMapLayer e pontos de transição |
| `art/earth/` | Azulejos, sprites e iluminação ambiente 2D |
| `tests/` | Integração da arena e rotas jogáveis do Centro Espacial |

Cada área tem seu próprio piso, camada de profundidade, limites de câmera, portais e pontos de chegada. As três plantas são autorais e os objetos compartilham texturas. Durante a troca, a área anterior sai da árvore e o jogador e a interface são mantidos.

## Testes automatizados

```sh
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/stage_01.gd --fixed-fps 60
godot --headless --path . --script res://tests/stage_02.gd --fixed-fps 60
godot --headless --path . --script res://tests/loading_screen.gd --max-fps 120
```

O teste da Etapa 02 percorre as salas e instalações pelas entradas, verifica as transições nos dois sentidos, os limites da câmera e a colisão de parede. Desempenho e conforto do toque devem ser validados em aparelho físico.
