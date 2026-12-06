# gt1-editor

Editor livre, **não oficial** e multiplataforma (Linux, Windows, macOS) para a pedaleira BOSS GT-1.
Qt Quick (QML) + C++20, MIDI via RtMidi.

![gt1-editor](docs/screenshot-v0.2.png)

> Estado: v0.3. Conecta, identifica a GT-1 e mostra o patch atual (só leitura).
> Cria e edita presets em arquivo `.tsl` (formato do BOSS Tone Studio), com cadeia de sinal, todos os 108 tipos de efeito/amp e seus parâmetros.
> Tem 44 presets sugeridos de clássicos do rock e do pop e uma ajuda com cada amp e efeito ilustrado.
> Idiomas: inglês, português, francês, alemão, espanhol e italiano.
> Lista os patches U01–U99 da GT-1, abre qualquer um no editor e grava o preset num slot de usuário.
> Antes de gravar, faz backup do slot e pede confirmação. Depois, relê o slot para conferir.

## Compilar e rodar

Precisa de Qt 6 (base, declarative), um compilador C++20 e, no Linux, `alsa-lib`.

```bash
bin/build            # qmake6 + make → build/gt1-editor
build/gt1-editor
bin/test             # testes, offscreen
bin/install          # Arch/Omarchy: pacote com makepkg, aparece no launcher
```

`build/gt1-editor --screenshot out.png [--size 1342x714] [--select delay] [--tab editor|presets|help]` renderiza sem abrir janela.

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
src/app       objetos expostos ao QML: patch, biblioteca, tema, idioma
src/data      params.json, blocks.json (gerados), gear.json (ajuda), presets.json
src/i18n      catálogos de tradução (en, pt-BR, fr, de, es, it)
scripts/      gen-params.py e gen-blocks.py geram src/data a partir do rascunho do mapa
src/qml       interface; visuals/ desenha cada bloco como hardware
tests/        Qt Test com pedaleira simulada (capturas reais)
docs/         plano, progresso e protocolo (sempre com fonte)
.github/workflows/  compilação e testes em Linux, Windows e macOS
```

Veja `NOTICE.md` para os componentes de terceiros.

## Licença

GPL-3.0-or-later. Veja `LICENSE` e, para os componentes de terceiros, `NOTICE.md`.
