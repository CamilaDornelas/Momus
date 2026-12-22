# MOMUS

> *Onde todos podem sorrir.*

**Demo de terror psicológico em pixel art**, com visão de cima (top-down), feita no **Godot 4.8**.
Projeto de **Camila Dornelas** para a residência de jogos (2026).

![Menu do jogo](docs/prints/01_menu.jpg)

---

## Sumário

- [Sobre o jogo](#sobre-o-jogo)
- [História](#história)
- [Prints](#prints)
- [Como jogar](#como-jogar)
- [Controles](#controles)
- [Download e execução](#download-e-execução)
- [Abrir o projeto no Godot](#abrir-o-projeto-no-godot)
- [Estrutura de pastas](#estrutura-de-pastas)
- [Como o projeto funciona](#como-o-projeto-funciona)
- [Créditos](#créditos)

---

## Sobre o jogo

**Momus** é um jogo de exploração e terror psicológico. A jogadora controla **Sara**,
uma menina que entra num circo que apareceu do nada no fim da rua, e descobre que as crianças
de lá foram aprisionadas.

A demo tem:

- **4 áreas exploráveis**: o lado de fora do circo, o salão, o corredor de serviço e a sala da Bailarina;
- **um enigma** de senha, resolvido com pistas espalhadas pelo corredor;
- **um boss**: a dança da Bailarina, um desafio de memória e ritmo com setas;
- **cutscenes ilustradas** nos momentos-chave, no estilo dos clássicos do gênero como *Mad Father* e *Ib*;
- **dois desfechos**: o fim da demo (vitória) e o game over;
- **sistema de autoestima**: os erros no boss diminuem a autoestima da Sara. Se ela chegar a zero, Momus vence.

---

## História

O jogo começa durante uma noite aparentemente normal. Sara está voltando para casa quando
percebe algo diferente no terreno vazio do fim da rua: um circo enorme. Ela não sabe quando
ele chegou. Não há cartazes, não houve anúncios. Ainda assim, ele está completamente montado,
com as luzes acesas e a música tocando. Uma placa enorme diz: **MOMUS**.

Uma fila silenciosa entra no circo. Por curiosidade, Sara entra também.

Lá dentro, ela conhece o dono do circo, **Momus**, e as crianças que vivem ali. Todas sorriem.
Sempre. Para sair, Sara vai precisar entender o que aconteceu com cada uma delas, começando
pela **Bailarina**, que dança sem parar.

---

## Prints

| | |
|:---:|:---:|
| ![Cutscene da rua](docs/prints/02_cutscene_rua.jpg) | ![O circo no fim da rua](docs/prints/03_cutscene_circo.jpg) |
| *Sara voltando para casa* | *O circo que apareceu do nada* |
| ![O circo Momus](docs/prints/04_lado_de_fora_circo.jpg) | ![A fila](docs/prints/05_lado_de_fora_fila.jpg) |
| *A placa MOMUS* | *A fila silenciosa* |
| ![Momus no palco](docs/prints/06_salao_momus.jpg) | ![Cutscene da fechadura](docs/prints/07_cutscene_fechadura.jpg) |
| *Momus aparece no salão* | *Pelo buraco da fechadura* |
| ![Corredor de serviço](docs/prints/08_corredor.jpg) | ![Sala da Bailarina](docs/prints/09_sala_bailarina.jpg) |
| *O corredor de serviço* | *A sala da Bailarina* |

![A dança da Bailarina](docs/prints/10_boss.jpg)
*O boss: repita os passos da Bailarina.*

---

## Como jogar

1. **Explore** cada sala e examine tudo. Quando aparecer o balão **[E]** em cima da Sara,
   dá para interagir com o que está perto.
2. Os **brilhinhos** mostram os objetos que ainda não foram examinados.
3. Siga o **objetivo** no canto superior esquerdo da tela.
4. **Itens** aparecem no canto superior direito. Eles são usados sozinhos quando a Sara
   interage com o lugar certo.
5. No **boss**, a Bailarina mostra uma sequência de passos (setas). Observe e repita com as
   setas ou W A S D. Cada erro, ou demora, diminui a **autoestima** da Sara.

---

## Controles

| Ação | Teclas |
|---|---|
| Andar | **W A S D** ou **setas** |
| Interagir / avançar diálogo | **E**, **Espaço** ou **Enter** |
| Escolher opção | **setas** ou **A / D** |
| Pausar (volume e voltar ao menu) | **Esc** |
| Pular cutscene do game over | **Esc** |
| Passos da dança (boss) | **setas** ou **W A S D** |

---

## Download e execução

**[⬇ Baixar o jogo (Google Drive)](https://drive.google.com/drive/folders/1Kfg1FlYKyaJOLrFC_UdFhv87_tq5kLcd?usp=drive_link)**

Versões para **Windows** (`Momus.exe`) e **Linux** (`MomusLinux.x86_64`).

### Windows

1. Baixe o `Momus.exe` (o jogo é um arquivo só).
2. Dê dois cliques para abrir.
3. Se aparecer **"O Windows protegeu o computador"**, clique em
   **Mais informações → Executar assim mesmo**. O aviso aparece porque o jogo não tem
   assinatura digital de empresa.

### Linux

1. Baixe o `MomusLinux.x86_64`.
2. Dê permissão de execução, uma vez só:
   ```bash
   chmod +x MomusLinux.x86_64
   ```
   ou pelo gerenciador de arquivos: botão direito → **Propriedades → Permissões →
   Permitir executar como programa**.
3. Abra com dois cliques ou pelo terminal:
   ```bash
   ./MomusLinux.x86_64
   ```

---

## Abrir o projeto no Godot

1. Instale o **Godot 4.8** (versão padrão, não a .NET): <https://godotengine.org/download>
2. Clone o repositório:
   ```bash
   git clone https://github.com/CamilaDornelas/Momus.git
   ```
3. No Godot, clique em **Importar** e escolha o arquivo `project.godot`.
4. Aperte **F5** para jogar.

**Exportar:** em **Projeto → Exportar**, já existem os perfis **Windows Desktop** e **Linux**.
Desmarque **"Exportar com Depuração"** ao exportar a versão final.

---

## Estrutura de pastas

```
Momus/
├── project.godot          configuração do projeto (autoloads, entradas, janela)
├── export_presets.cfg     perfis de exportação (Windows e Linux)
├── CREDITOS.txt           créditos e licenças de todos os recursos
├── ANOTACOES.txt          anotações de desenvolvimento
│
├── scenes/                cenas do Godot (.tscn)
│   ├── ui/                menu.tscn, hud.tscn (HUD + tela de pausa)
│   ├── salas/             lado_de_fora, salao, corredor, sala_bailarina, boss_bailarina
│   ├── cutscenes/         inicio.tscn (a rua), fechadura.tscn
│   ├── historia/          game_over.tscn, fim_da_demo.tscn
│   └── player/            player.tscn (a Sara)
│
├── scripts/               código (GDScript)
│   ├── autoload/          sistemas globais: game, audio, dialogue, hud, transition, atmosfera
│   ├── salas/             room.gd (base das salas) + o script de cada sala
│   ├── objetos/           interactable.gd, combo_lock.gd (cadeado), flicker.gd (luzes), wall.gd
│   ├── cutscenes/         scripts das cutscenes com imagens
│   ├── historia/          tela_historia.gd (base), game_over.gd, fim_da_demo.gd
│   ├── player/            player.gd
│   └── ui/                menu.gd, volume_controls.gd, botao_menu.gd
│
├── art/                   imagens
│   ├── personagens/       Sara, crianças, Bailarina, Momus (spritesheets)
│   ├── cenario/           objetos de cada sala (fora, salao, corredor, sala_bailarina)
│   ├── tiles/             tilesets (chão e bordas com colisão)
│   ├── cutscenes/         ilustrações das cutscenes
│   ├── fundos/            céu do lado de fora e fundo do boss
│   ├── ui/                capa do menu e setas do boss
│   └── fx/                textura de luz
│
├── audio/
│   ├── musica/            menu, circo, bailarina, momus
│   └── sfx/               efeitos (passo, botao, pegar_item, destrancar, grito_crianca...)
│
├── fonts/                 fontes e licenças (OFL)
├── aseprite_fontes/       arquivos originais do Aseprite (o Godot ignora esta pasta)
└── docs/prints/           imagens deste README (o Godot ignora esta pasta)
```

---

## Como o projeto funciona

### Sistemas globais (`scripts/autoload/`)

Carregados uma vez e disponíveis em qualquer cena:

| Autoload | Função |
|---|---|
| **Game** | estado do jogo: *flags* (o que já aconteceu), itens, autoestima, objetivo |
| **Audio** | música e efeitos, chamados pelo **nome** do arquivo; volume salvo entre sessões |
| **Dialogue** | caixa de diálogo (`Dialogue.say([...])`) e escolhas (`Dialogue.ask(...)`) |
| **Hud** | objetivo, itens, barra de autoestima e menu de pausa |
| **Transition** | escurecer a tela e trocar de sala |
| **Atmosfera** | poeira, vinheta e granulado por cima do jogo |

### Salas

Cada sala é uma cena em `scenes/salas/` com um script que estende `Room`. Os objetos
interativos usam o `Interactable` e se configuram pelo **Inspetor**:

- **Falas:** o que aparece ao examinar (e nas vezes seguintes);
- **Requisitos:** item ou condição necessária;
- **Resultado:** dar itens, marcar uma flag, levar para outra sala ou disparar um evento.

As cenas maiores (o Momus no palco, a fila, o susto) ficam no script de cada sala.

### Criar uma fase nova

1. Duplique uma sala existente e crie um script que comece com `extends Room`.
2. Ligue as salas com um objeto que tenha **Go To Scene** e **Go To Spawn**.
3. No boss da fase, ao perder, chame `Game.game_over(scene_file_path)`. Ao vencer, vá para a próxima sala.

---

## Créditos

- **Camila Dornelas**: história, game design, personagens, cenários e tilesets em pixel art.
- **Programação:** GDScript.
- **Ilustrações das cutscenes:** geradas por IA a partir de prompts da autora, com ajustes.
- **Risadas do Momus:** gravadas pelo pai da autora.
- **Sons do Freesound:** aplausos (Alterr, CC BY-NC 3.0) e grito do susto (Wavewire, CC BY 4.0).
- **Fontes:** Crimson Text e IM Fell English (SIL Open Font License).
- **Ferramentas:** Godot Engine 4.8, Aseprite, Photoshop.

A lista completa, com links e licenças, está em [CREDITOS.txt](CREDITOS.txt).
