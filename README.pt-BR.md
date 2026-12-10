# GT-1 Editor

**Português** · [English](README.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md)

### O editor que a sua BOSS GT-1 merecia: claro, rápido e em qualquer computador.

Monte timbres arrastando blocos, veja cada efeito desenhado como o pedal de verdade e leve para a pedaleira os timbres de **224 músicas famosas**, prontos para tocar. Roda no **Windows, macOS e Linux**. É livre e gratuito.

![Editor: cadeia de sinal e amplificador](docs/screenshots/pt-BR/01-editor.png)

> Projeto independente e **não oficial**, sem ligação com a BOSS ou a Roland. Versão 0.3, em teste: faça backup dos seus patches antes de gravar na pedaleira (o editor também faz).

## Por que este projeto existe

O GT-1 Editor nasceu de uma necessidade pessoal. Sou designer, guitarrista e cientista da computação, e a GT-1 é uma ótima pedaleira: pequena, com som de verdade e muitos recursos. O software que vem com ela não acompanha. Na minha experiência, ele só rodava no Windows, era lento e tinha uma interface confusa, e editar um timbre virava uma tarefa difícil.

Então juntei as três coisas que eu faço: **design** para uma interface clara, **guitarra** para saber o que importa na hora de tocar e **computação** para fazer tudo funcionar direito em qualquer sistema.

Outro ponto que fazia falta: saber **como montar o timbre de uma música**. Por isso o editor vem com uma biblioteca de músicas que mostra, bloco por bloco, como configurar a cadeia de sinal para chegar perto do som original.

## Destaques

- 🖥️ **Funciona em qualquer computador.** Windows, macOS e Linux, com instalador e pacotes prontos.
- 🎛️ **Interface clara e rápida.** A cadeia de sinal fica à vista, e você arrasta para mudar a ordem e liga ou desliga cada bloco com um clique. Cada amp e pedal é desenhado como o equipamento de verdade, com knobs que você gira com o mouse.
- 🎸 **224 timbres de músicas famosas.** O top 100 mundial, o top 40 do Brasil e o top 10 da França, Alemanha, Espanha e Itália, além de 44 clássicos. Cada um traz o equipamento original, a cadeia montada na GT-1 e dicas de como tocar.
- 🎤 **Repertório do show.** Escolha até 99 músicas, coloque na ordem do show e grave tudo na pedaleira de uma vez.
- 🛟 **Seguro.** O editor faz backup de cada slot antes de gravar e confere depois. Qualquer slot pode ser restaurado.
- 📖 **Ajuda ilustrada.** Explica cada um dos 108 amps e efeitos e mostra o equipamento real em que cada um se inspira.
- 🌍 **6 idiomas.** Português, inglês, francês, alemão, espanhol e italiano.
- 🔄 **Atualiza com um clique.** Clique na versão, no canto inferior direito, para buscar e instalar a versão nova.
- 💚 **Livre e gratuito.** Código aberto (GPL-3.0).

## O objetivo

**Dar a quem toca guitarra um editor moderno, bonito e fácil para as pedaleiras BOSS, em qualquer sistema.**

A GT-1 é a primeira. A ideia é atender outros modelos da BOSS, mas cada pedaleira precisa ser testada no equipamento de verdade antes, porque o editor grava na memória dela. **Se você tem outra pedaleira BOSS e quer ajudar** (emprestando, testando ou mandando capturas MIDI), abra uma [issue](https://github.com/danielcarli/gt1-editor/issues).

## Instalar

Baixe da [última versão](https://github.com/danielcarli/gt1-editor/releases/latest) ou use os comandos abaixo. Os links passam a funcionar quando a primeira versão for publicada. Até lá, os pacotes de cada commit ficam nos artefatos do [CI](https://github.com/danielcarli/gt1-editor/actions).

| Sistema | Como instalar |
|---|---|
| **Windows** 10/11 | Baixe e rode o [instalador](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-windows-x64-setup.exe). Sem instalar: [.zip](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-windows-x64.zip). |
| **Ubuntu, Debian, Mint, Pop!_OS** | `wget https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-amd64.deb && sudo apt install ./gt1-editor-linux-amd64.deb` |
| **Fedora** | `sudo dnf install https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-x86_64.rpm` |
| **openSUSE** | `sudo zypper install --allow-unsigned-rpm https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-x86_64.rpm` |
| **Arch, Manjaro, Omarchy** | `yay -S gt1-editor` (AUR, quando publicado; até lá: `git clone` deste repositório e `bin/install`) |
| **macOS** | Baixe o [.dmg](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-macos.dmg) e arraste para Aplicativos. |

Depois de instalar, o **GT-1 Editor** aparece no menu de aplicativos. Ligue a GT-1 no USB e abra o editor: ele encontra a pedaleira sozinho.

- **Windows:** o instalador não é assinado, então o SmartScreen pode avisar. Clique em "Mais informações" e depois em "Executar assim mesmo". Se o Windows não reconhecer a GT-1, instale o driver USB da BOSS para a GT-1 (site da BOSS, seção de suporte).
- **macOS:** o app não é assinado. Na primeira vez, clique com o botão direito no app, escolha "Abrir" e confirme.
- **Linux:** os pacotes `.deb` e `.rpm` trazem o próprio Qt em `/opt/gt1-editor` e não dependem do Qt da distro. O CI testa a instalação no Ubuntu 22.04 e 24.04, no Debian 12, no Fedora 41 e no openSUSE Tumbleweed (64 bits).
- **Atualizar:** clique na versão, no canto inferior direito do app. No Windows e nos pacotes `.deb`/`.rpm`, ele baixa e instala sozinho. No macOS ele abre o `.dmg`. No AUR, atualize pelo `yay`.

## Como usar

### 1. Editar um timbre

Clique num bloco da cadeia para ver os controles dele. Arraste para mudar a ordem e use o botão redondo para ligar ou desligar.
O painel da direita mostra em tamanho grande o valor do knob que você está mexendo, junto com todos os parâmetros do bloco.

![Editor com o delay selecionado](docs/screenshots/pt-BR/02-editor-delay.png)

### 2. Escolher o timbre de uma música

Na aba **Presets**, filtre por país e por gênero, ou busque por música, artista ou guitarrista.
Cada preset mostra o equipamento original, a cadeia montada na GT-1, uma dica de como tocar e as fontes. "Abrir no editor" carrega o timbre para você ajustar.

![Presets sugeridos](docs/screenshots/pt-BR/03-presets.png)

Os filtros ficam em duas linhas: **país** (Internacional, Brasil, França, Alemanha, Espanha, Itália) e **gênero** (Rock, Metal, Alternativo e punk…). Cada família de gêneros se abre nos gêneros dela, e cada filtro mostra quantos presets tem.
Quando a pedaleira não tem o recurso do original (violão, teclado, duas guitarras, Leslie, talk box, afinação diferente), o preset simplifica e a dica explica o que mudou.

![Filtro: Brasil e Rock](docs/screenshots/pt-BR/04-presets-filter.png)

### 3. Montar o repertório e gravar na pedaleira

Na aba **Repertório**, marque as músicas à direita (ou use "Pôr no repertório" num preset). Para mudar a ordem, arraste pelo ⋮⋮ ou use ↑ ↓.
Cada música vai para um slot, a partir do que você escolher em "Começar em". Com a GT-1 conectada, a lista mostra o patch que cada slot tem hoje.

![Repertório](docs/screenshots/pt-BR/05-setlist.png)

"Gravar na GT-1" mostra slot por slot o que sai e o que entra e pede uma confirmação.
Cada slot ganha um backup (`.tsl` e `.bin`) antes de ser gravado e é relido depois para conferir. Dá para parar no meio, e qualquer slot volta com "Restaurar um backup…".

![Confirmação antes de gravar o repertório](docs/screenshots/pt-BR/06-setlist-write.png)

### 4. Guardar os seus presets

"Salvar em Meus presets…" (Ctrl+B) guarda o patch que você está editando, com todos os blocos e valores, com um nome e notas seus. A aba **Meus presets** lista todos, prontos para abrir no editor ou entrar no repertório.
"Importar…" e "Exportar…" leem e gravam arquivos do BOSS TONE STUDIO (`.tsl`), com um patch ou um live set inteiro por arquivo.

![Meus presets](docs/screenshots/pt-BR/08-my-presets.png)

### 5. Entender cada amp e efeito

A aba **Ajuda** (F1) explica cada amp e efeito da GT-1 e mostra o equipamento real em que cada um se inspira, com o mesmo desenho que aparece no editor. O botão **?** de cada bloco mostra a mesma explicação sem sair da tela.

![Ajuda](docs/screenshots/pt-BR/07-help.png)

## Atalhos

| Tecla | Ação |
|---|---|
| `1` … `0` | Selecionar um bloco |
| `[` `]` | Bloco anterior / próximo |
| `{` `}` | Mover o bloco selecionado na cadeia |
| `T` | Ligar/desligar o bloco selecionado |
| `↑` `↓` | Mudar o knob em foco (Shift: ×10) |
| `R` | Reler o nome do patch |
| `M` | Mostrar/esconder o monitor MIDI |
| `Ctrl+N` `Ctrl+O` `Ctrl+S` | Novo, abrir, salvar preset |
| `Ctrl+B` | Salvar em Meus presets |
| `Ctrl+Tab` `Ctrl+Shift+Tab` | Próxima aba / anterior (também `Ctrl+PgDn` `Ctrl+PgUp`) |
| `Ctrl+1` … `Ctrl+9` | Ir para uma aba (9: a última) |
| `Tab` `Enter` | Próximo controle / acionar; as setas andam nas listas |
| `Alt+↑` `Alt+↓` `Delete` | Repertório: mover ou tirar a música em foco |
| `F1` | Aba de ajuda (amps e efeitos) |
| `?` | Lista de atalhos |
| `Q` | Sair |

Todas as funções funcionam pelo teclado, e os controles têm nomes, estados e valores para leitores de tela.

## Para desenvolvedores

Feito em Qt 6 Quick (QML) + C++20, com MIDI via RtMidi. Para compilar, você precisa de Qt 6 (base, declarative), um compilador C++20 e, no Linux, `alsa-lib`.

```bash
bin/build            # qmake6 + make → build/gt1-editor
build/gt1-editor
bin/test             # testes, offscreen
bin/install          # Arch/Omarchy: pacote com makepkg a partir desta árvore
bin/screenshots      # gera as imagens deste README nos 6 idiomas (Windows: bin\screenshots.ps1)
bin/measure          # mede CPU e memória, para comparar antes e depois de uma mudança (Windows: bin\measure.ps1)
```

`build/gt1-editor --screenshot out.png [--size 1342x714] [--select delay] [--on delay] [--tab editor|presets|setlist|help] [--setlist id1,id2…] [--dialog …] [--language pt-BR] [--offline]` renderiza sem abrir janela.

Os pacotes são feitos no CI (`.github/workflows/build.yml`): `packaging/linux` (`.deb`/`.rpm` com nfpm), `packaging/windows` (Inno Setup) e `packaging/aur`. Uma tag `v*` publica tudo numa Release do GitHub.

```
src/core      protocolo Roland, dispositivo, parâmetros, blocos, patch e formato .tsl (só QtCore)
src/platform  RtMidi (ALSA / WinMM / CoreMIDI)
src/app       objetos expostos ao QML: patch, biblioteca, repertório, slots, atualização, tema, idioma
src/data      params.json, blocks.json (gerados), gear.json (ajuda), presets.json
src/i18n      catálogos de tradução (en, pt-BR, fr, de, es, it)
src/qml       interface; visuals/ desenha cada bloco como hardware
scripts/      geram src/data a partir do mapa de endereços
tests/        Qt Test com pedaleira simulada (capturas reais)
tools/        presetcheck: valida as receitas de presets
packaging/    .deb/.rpm, instalador do Windows, AUR
docs/         plano, progresso e protocolo (sempre com fonte)
```

## Licença

GPL-3.0-or-later. Veja `LICENSE` e, para os componentes de terceiros, `NOTICE.md`. BOSS e GT-1 são marcas da Roland Corporation, citadas só para identificar o equipamento compatível.
