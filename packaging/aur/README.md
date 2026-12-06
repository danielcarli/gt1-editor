# Pacote AUR

O `PKGBUILD` daqui compila uma versão com tag do GitHub (`v$pkgver`) contra o Qt do sistema.
O `pkgbuild/PKGBUILD` da raiz continua sendo o do `bin/install`, que empacota a árvore local.

## Publicar pela primeira vez

Precisa de uma conta no AUR com a chave SSH cadastrada, e da tag `v0.3.0` já publicada no GitHub.

```sh
git clone ssh://aur@aur.archlinux.org/gt1-editor.git /tmp/aur-gt1-editor
cp packaging/aur/PKGBUILD /tmp/aur-gt1-editor/
cd /tmp/aur-gt1-editor
updpkgsums                      # troca SKIP pelo sha256 do tarball da tag
makepkg -si                     # testa: compila, roda os testes, instala
makepkg --printsrcinfo > .SRCINFO
git add PKGBUILD .SRCINFO && git commit -m "gt1-editor 0.3.0" && git push
```

## Nova versão

Suba `pkgver` (e volte `pkgrel` para 1) no `packaging/aur/PKGBUILD`, depois repita os passos acima a partir do `cp`.
