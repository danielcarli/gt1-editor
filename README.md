# gt1-editor

Editor livre, **não oficial** e multiplataforma (Linux, Windows, macOS) para a pedaleira BOSS GT-1.
Qt Quick (QML) + C++20, MIDI via RtMidi.

![Editor: cadeia de sinal e preamp](docs/screenshots/01-editor.png)

- Edita presets com cadeia de sinal, os 108 tipos de amp e efeito e todos os parâmetros. Abre e salva `.tsl` (formato do BOSS Tone Studio).
- **224 presets sugeridos**: 44 clássicos, o **top 100 mundial**, o **top 40 do Brasil** e o **top 10 da França, Alemanha, Espanha e Itália** de músicas de guitarra, montados dentro dos limites da GT-1.
- **Repertório**: escolha até 99 músicas, ponha na ordem do show e grave tudo de uma vez nos slots U01–U99.
- Lista os patches da GT-1, abre qualquer um no editor e grava num slot de usuário. Sempre faz backup do slot antes e confere depois.
- Ajuda ilustrada de cada amp e efeito. Idiomas: português, inglês, francês, alemão, espanhol e italiano.

> Estado: v0.3, em teste. Faça backup dos seus patches antes de gravar na pedaleira.

## Instalar

Baixe da [última versão](https://github.com/danielcarli/gt1-editor/releases/latest) ou use os comandos abaixo. Os links passam a funcionar quando a primeira versão for publicada; até lá, os pacotes de cada commit ficam nos artefatos do [CI](https://github.com/danielcarli/gt1-editor/actions).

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
- **Linux:** os pacotes `.deb` e `.rpm` trazem o próprio Qt em `/opt/gt1-editor`, sem depender do Qt da distro. O CI testa a instalação no Ubuntu 22.04 e 24.04, no Debian 12, no Fedora 41 e no openSUSE Tumbleweed (64 bits).

## Como usar

### 1. Editar um preset

Clique num bloco da cadeia para ver os controles dele. Arraste o bloco para mudar a ordem e use o botão redondo para ligar ou desligar.
O painel da direita mostra o valor grande do knob em foco e todos os parâmetros do bloco.

![Editor com o delay selecionado](docs/screenshots/02-editor-delay.png)

### 2. Escolher um timbre pronto

Na aba **Presets sugeridos**, filtre por país (Internacional, Brasil, França, Alemanha, Espanha, Itália) e por gênero. Os gêneros ficam agrupados em famílias (Rock, Metal, Alternativo e punk…), e cada família abre os gêneros dela. Cada filtro mostra quantos presets tem.
Cada preset traz o equipamento original, a cadeia montada na GT-1, uma dica de como tocar e as fontes. "Abrir no editor" carrega o timbre para você ajustar.

![Presets sugeridos](docs/screenshots/03-presets.png)

Quando a pedaleira não tem o recurso do original (violão, teclado, duas guitarras, Leslie, talk box, afinação diferente), o preset simplifica e a dica explica o que mudou.

![Filtro: Brasil e Rock](docs/screenshots/04-presets-brasil.png)

### 3. Montar o repertório e gravar na pedaleira

Na aba **Repertório**, marque as músicas à direita (ou use "Pôr no repertório" num preset). Arraste pelo ⋮⋮ ou use ↑ ↓ para mudar a ordem.
Cada música vai para um slot, a partir do slot escolhido em "Começar em". Com a GT-1 conectada, a lista mostra o patch que cada slot tem hoje.

![Repertório](docs/screenshots/05-setlist.png)

"Gravar na GT-1" mostra slot por slot o que sai e o que entra e pede uma confirmação.
Cada slot ganha um backup (`.tsl` e `.bin`) antes de ser gravado e é relido depois para conferir. Dá para parar no meio, e qualquer slot volta com "Restaurar um backup…".

![Confirmação antes de gravar o repertório](docs/screenshots/06-setlist-gravar.png)

### 4. Consultar a ajuda

A aba **Ajuda** (F1) explica cada amp e efeito da GT-1, com o equipamento real em que se inspira.

![Ajuda](docs/screenshots/07-ajuda.png)

## Compilar a partir do código

Precisa de Qt 6 (base, declarative), um compilador C++20 e, no Linux, `alsa-lib`.

```bash
bin/build            # qmake6 + make → build/gt1-editor
build/gt1-editor
bin/test             # testes, offscreen
bin/install          # Arch/Omarchy: pacote com makepkg a partir desta árvore
```

`build/gt1-editor --screenshot out.png [--size 1342x714] [--select delay] [--tab editor|presets|setlist|help] [--setlist id1,id2…] [--dialog …] [--offline]` renderiza sem abrir janela (é assim que as imagens acima são geradas).

Os pacotes são feitos no CI (`.github/workflows/build.yml`): `packaging/linux` (`.deb`/`.rpm` com nfpm), `packaging/windows` (Inno Setup) e `packaging/aur`.
Uma tag `v*` publica tudo numa Release do GitHub.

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
| `F1` | Aba de ajuda (amps e efeitos) |
| `?` | Lista de atalhos |
| `Q` | Sair |

## Estrutura

```
src/core      protocolo Roland, dispositivo, modelo de log (só QtCore)
src/platform  RtMidi (ALSA / WinMM / CoreMIDI)
src/core      também: tabelas de parâmetros e blocos, patch e formato .tsl
src/app       objetos expostos ao QML: patch, biblioteca, repertório, slots, tema, idioma
src/data      params.json, blocks.json (gerados), gear.json (ajuda), presets.json
src/i18n      catálogos de tradução (en, pt-BR, fr, de, es, it)
scripts/      gen-params.py e gen-blocks.py geram src/data a partir do rascunho do mapa
src/qml       interface; visuals/ desenha cada bloco como hardware
tests/        Qt Test com pedaleira simulada (capturas reais)
docs/         plano, progresso e protocolo (sempre com fonte)
tools/        presetcheck: valida as receitas de presets e lista o vocabulário da GT-1
packaging/    .deb/.rpm, instalador do Windows, AUR
.github/workflows/  compilação, testes e pacotes em Linux, Windows e macOS
```

Veja `NOTICE.md` para os componentes de terceiros.

## Licença

GPL-3.0-or-later. Veja `LICENSE` e, para os componentes de terceiros, `NOTICE.md`.
