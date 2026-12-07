# Por fazer

## Release v0.3

- [ ] Repetir o teste real de gravação num slot sem importância, com o fluxo de gravação corrigido (sempre com backup antes)
- [ ] Empacotar a v0.3 com `bin/install`
- [ ] Publicar a v0.3.0: `git tag v0.3.0 && git push origin v0.3.0` (o CI cria a Release com instalador, .deb, .rpm, .dmg); só depois do teste de gravação
- [ ] Publicar no AUR com a conta do dono (passos em `packaging/aur/README.md`; precisa da tag v0.3.0)
- [ ] Confirmar no Windows que a janela não trava mais ao abrir (Canvas em thread própria, popups de ajuda sob demanda)

## Perguntas em aberto

- [ ] Confirmar a ordem da cadeia na tela MEMORY EDIT
- [ ] Teste só na memória temporária: quais valores o GT-1 recusa (precisa de OK antes)

## Pedidos de 6 dez 2026

- [x] Instalador para Windows
- [x] Pacotes para as principais distros Linux, com instruções rápidas de instalação no README
- [x] Mais capturas de tela das funções e do fluxo de trabalho no README
- [x] Presets baseados em músicas (top 100 mundial e top 40 Brasil de guitarra), adaptados aos limites do GT-1, além dos 44 atuais
- [x] Repertório: escolher até 99 presets, ordenar e gravar em sequência nos slots
- [ ] Testar a gravação do repertório na GT-1 real com 2 ou 3 músicas em slots sem importância (depois do teste de gravação simples)
- [x] Top 10 de guitarra da França, Alemanha, Espanha e Itália no catálogo de presets
- [ ] Ouvir e ajustar na pedaleira as receitas dos 180 presets novos (quase todas montadas de ouvido)
- [ ] Testar a atualização pelo app depois da v0.3.1 (Windows, .deb, .rpm, macOS); conferir se os pacotes Linux levam o plugin TLS do Qt
- [ ] Confirmar na GT-1 real que trocar de patch no pedal carrega o patch no editor (com e sem o PC OUT ligado)
