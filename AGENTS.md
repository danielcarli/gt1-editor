# AGENTS.md

Projeto: editor livre e multiplataforma (Linux, Windows, macOS) para a pedaleira BOSS GT-1, em **Qt Quick (QML) + C++20**, MIDI via RtMidi.
O protótipo antigo em Electron fica em `prototypes/electron/` só como referência visual.

## Antes de começar

1. Leia `docs/PLANO.md`: objetivo, arquitetura, fases e regras.
2. Leia `docs/PROGRESSO.md` para saber em que fase o projeto está.
3. Consulte `docs/protocol/gt1-address-map.md` antes de mexer em qualquer endereço SysEx.

## Regras inegociáveis

- Não invente endereços SysEx nem o model ID. Toda informação de protocolo precisa de fonte documentada.
- Não escreva em slots de usuário da pedaleira sem backup e sem confirmação do dono.
- Respeite as camadas: `src/core` (protocolo e lógica, só QtCore, sem GUI) → `src/platform` (RtMidi) → `src/app` (QObjects expostos ao QML) → `src/qml` (layout e interação). O QML nunca fala MIDI direto.
- Mantenha `bin/test` passando e `bin/build` sem erros.
- Textos visíveis em inglês com `qsTr()`, traduzidos em `src/i18n/*.json` (pt-BR obrigatório).
- Cores com transparência no QML são `#AARRGGBB` (não `#RRGGBBAA`).
- Ao terminar uma tarefa, atualize `docs/PROGRESSO.md`.

## Idioma

Documentação em português. Código, identificadores e mensagens de commit em inglês.
