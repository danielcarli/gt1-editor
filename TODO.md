# Por fazer

## Release v0.3

- [ ] Repetir o teste real de gravação num slot sem importância, com o fluxo de gravação corrigido (sempre com backup antes)
- [ ] Empacotar a v0.3 com `bin/install`
- [x] Publicar a v0.3.0: `git tag v0.3.0 && git push origin v0.3.0` (o CI cria a Release com instalador, .deb, .rpm, .dmg); só depois do teste de gravação — publicada em 6 dez 2026 (release no GitHub; o teste de gravação continua pendente)
- [ ] Publicar no AUR com a conta do dono (passos em `packaging/aur/README.md`; precisa da tag v0.3.0)
- [x] Confirmar no Windows que a janela não trava mais ao abrir: confirmado pelo dono na v0.4.1 (8 dez 2026)

## Perguntas em aberto

- [ ] Confirmar a ordem da cadeia na tela MEMORY EDIT
- [ ] Teste só na memória temporária: quais valores o GT-1 recusa (precisa de OK antes)

## Pedidos de 6 dez 2026

- [x] Instalador para Windows
- [x] Pacotes para as principais distros Linux, com instruções rápidas de instalação no README
- [x] Mais capturas de tela das funções e do fluxo de trabalho no README
- [x] Presets baseados em músicas (top 100 mundial e top 40 Brasil de guitarra), adaptados aos limites do GT-1, além dos 44 atuais
- [x] Repertório: escolher até 99 presets, ordenar e gravar em sequência nos slots
- [x] Testar a gravação do repertório na GT-1 real com 2 ou 3 músicas em slots sem importância: feito pelo dono (informado em 8 dez 2026)
- [x] Top 10 de guitarra da França, Alemanha, Espanha e Itália no catálogo de presets
- [ ] Ouvir e ajustar na pedaleira as receitas dos 180 presets novos (quase todas montadas de ouvido)
- [ ] Testar a atualização pelo app depois da v0.3.1 (Windows, .deb, .rpm, macOS); conferir se os pacotes Linux levam o plugin TLS do Qt
- [ ] Confirmar na GT-1 real que trocar de patch no pedal carrega o patch no editor (com e sem o PC OUT ligado)

## Pedidos de 8 dez 2026

- [x] Aba própria "Meus presets" ao lado da aba do editor: entre "Editor" e "Presets"
- [x] Importar e exportar os presets do dono no padrão da BOSS (arquivos `.tsl` do BOSS TONE STUDIO)
- [ ] Dono: testar "Importar…" e "Exportar…" pela janela de arquivos do Windows e abrir um `.tsl` exportado no BOSS TONE STUDIO
- [x] Abas pelo teclado, como num navegador: Ctrl+Tab / Ctrl+Shift+Tab, Ctrl+PgDn / Ctrl+PgUp, Ctrl+1 a Ctrl+8, Ctrl+9 (última)
- [x] Todas as funções pelo teclado (Tab, Enter/Espaço, setas nas listas) e nomes, tipos e estados para leitor de telas
- [ ] Dono: testar com um leitor de telas de verdade (NVDA ou Narrador do Windows) e dizer o que soa estranho ou falta

## Desempenho (9 dez 2026)

Medições e o que já foi feito em `docs/PROGRESSO.md`. Repetir com `bin/measure` (Windows: `bin\measure.ps1`).

- [x] Animações contínuas trocadas por versões de baixa taxa (pontos de estado a 2 por segundo; ponto do delay a 12 por segundo, parando sozinho)
- [x] Script de medição em `bin/`
- [ ] Miniaturas da Ajuda como imagem, desenhadas uma vez no tamanho do cartão (hoje ~114 MB e metade da CPU da abertura); conferir as 125 miniaturas
- [ ] Opcional: não remontar a lista de blocos nem refazer a busca do texto de ajuda a cada valor de knob
- [ ] Opcional: guardar presets e equipamentos numa forma só (hoje ficam em JSON e em lista convertida)
- [ ] Opcional: investigar os 183 MB do editor sozinho (quanto é do Qt)
- [ ] Dono: rodar `bin\measure.ps1` com a GT-1 conectada e, se puder, numa máquina mais lenta; rodar `bin/measure` no Linux (ainda não testado)
