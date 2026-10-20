# qwer

## install
```bash
git clone "https://github.com/aca/dotfiles.git" ~/src/github.com/aca/dotfiles --recursive --shallow-submodules -j 4 
git clone "https://github.com/aca/dotfiles.nostow.git" ~/src/github.com/aca/dotfiles.nostow
cd ~/src/github.com/aca

bash -c "stow --delete -v --target $HOME dotfiles"

bash -c "stow -v --target $HOME dotfiles dotfiles.nostow"
bash -c "stow -v --target $HOME dotfiles"
```

## keys
```
curl -L github.com/aca.keys > ~/.ssh/authorized_keys
```
