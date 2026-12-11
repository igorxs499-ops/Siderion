# SIDÉRION — Etapa 01.1

Fundação jogável em Godot 4.7 e GDScript tipado. A arena 2D em três quartos usa o renderizador Compatibility e funciona offline. O alvo Android é horizontal.

## Perspectiva e câmera

A arena usa arte 2D em três quartos com os eixos do terreno alinhados à tela. Topos, frentes e sombras de contato fazem parte da arte. Os pontos de ordenação ficam no plano dos pés e das bases; todas as sombras são desenhadas abaixo dos sprites.

Selecione `Depth/Player/Camera` na cena `world/training_ground.tscn` para ajustar **Base Zoom** no Inspetor. O padrão é 1,25×. Os limites da câmera são configuráveis em **World Bounds**, em pixels do terreno.

## Jogar

- Abra o `project.godot` no Godot 4.7 (verificado com 4.7.2) e pressione **F5**.
- Use **WASD** ou **setas**. No Android, arraste o joystick no canto inferior esquerdo. O mouse também opera o joystick no computador.
- Contorne os caixotes e pilares para verificar a ordenação visual pelos pés do personagem e a base dos objetos. Explore as bordas para testar os limites da câmera.
- No Android, baixe o APK de depuração da [release da Etapa 01.1](https://github.com/igorxs499-ops/Siderion/releases/tag/v0.1.1) e instale-o em um dispositivo ARM com Android 7.0 ou superior.

## Exportar para Android

1. No Godot, instale os **Export Templates** da mesma versão do editor.
2. Instale o JDK (o build foi preparado com OpenJDK 21) e o SDK do Android com Platform Tools e Build Tools 36.0.0. Configure os dois caminhos em **Editor → Editor Settings → Export → Android**.
3. Crie a pasta `build/` na raiz. Em **Project → Export**, selecione o preset **Android**, marque **Export With Debug** e exporte para `build/Siderion-etapa-01-1.apk`. O Godot pode gerar sua própria chave de depuração. Se configurar uma chave, mantenha o arquivo e a senha fora do repositório.
4. Instale o APK no aparelho. Com depuração USB, também é possível usar `adb install -r build/Siderion-etapa-01-1.apk`. Uma instalação anterior assinada com outra chave precisa ser removida para poder instalar este APK.

## Estrutura

| Caminho | Conteúdo |
| --- | --- |
| `world/` | Arena, piso, obstáculos instanciáveis, limites físicos e integração da cena |
| `actors/player/` | Cena e movimentação do CharacterBody2D |
| `input/` | Leitura de ações do teclado e seleção do joystick |
| `camera/` | Acompanhamento e limites configuráveis |
| `ui/` | Joystick, interface ancorada e contador de FPS |
| `art/` | SVGs provisórios originais |
| `tests/` | Teste de integração executado pelo Godot |

## Teste de integração

No diretório do projeto:

```sh
godot --headless --editor --path . --import
godot --headless --path . --script res://tests/stage_01.gd --fixed-fps 60
```

O teste cobre as oito direções, velocidade diagonal, colisão, parada ao soltar a entrada, limites da câmera, configuração do Y-sort e eventos de toque simulados. Os 60 FPS são a meta em aparelho. Valide desempenho, conforto do toque e câmera no dispositivo Android escolhido.
