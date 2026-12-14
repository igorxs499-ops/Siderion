# Estado do projeto • v0.5.0

Base anterior verificada no GitHub em `c07988c`. O jogo anterior chegava até a personalização capilar. A introdução, a abertura, o menu, os modelos e os atlas originais foram preservados. O cenário cinza e a arena de teste antigos não participam da campanha.

## Retomada

Use Godot 4.7.2 na raiz da branch main. A cena inicial é LoadingScreen. O fluxo de entrada passa por main_menu, NewJourneyMenu e FlightPortrait. O perfil confirmado contém nome, país, identidade, nível, modelo, cabelo e RGB. FlightMission.begin inicia um slot. A cena Expedition recebe o dicionário antes de entrar na árvore.

- `expedition/archive.gd` grava no diretório local user://. Cada slot usa flight_N.sav, temporário, SHA-256 e uma cópia anterior .bak. Formato binário versão 1 sem desserialização de objetos. Nunca usar o número de uma jornada existente para uma nova partida.
- `atlas.gd` contém 16 destinos do Sistema Solar e 8.192 sistemas simulados, com seis corpos por sistema, em 64 grupos galácticos. A chave do corpo e a coordenada do setor determinam o cenário. Manter IDs, algoritmo e ordem para proteger os saves.
- `mission.gd`, `life_support.gd` e `story.gd` guardam as regras. O índice de tarefa é persistido. Migrar antes de reordenar o roteiro.
- `expedition.gd`, `Expedition.tscn`, `terrain.gd`, `station.gd`, `suit.gd` e `light.gdshader` cuidam da sala ativa, controles, A*, colisões e desenho 2D. AStarGrid2D considera as estações. Os detalhes do chão são decorativos.
- `flight_ui.gd`, `chart.gd` e `desk.gd` apresentam os comandos e painéis. As preferências são do SettingsManager.
- `tests/mission.gd` e `tests/expedition.gd` exercitam regras e fluxo. Executar em perfil de dados isolado.

Prioridade imediata em [DEVELOPMENT_ROADMAP.md](DEVELOPMENT_ROADMAP.md). Consultar também [KNOWN_ISSUES.md](KNOWN_ISSUES.md) e [TEST_REPORT.md](TEST_REPORT.md).
