# Aliases
alias vim="nvim"
alias music="rmpc"
alias dbee="z /StorageBtw/TuiApp/dbee/src/ && ./dbee"
alias job="chafa --scale max \
      --symbols=braille \
      --colors=full \
      --fg-only \
      --dither=none \
      /home/dfltplyr/Pictures/meme/j*b.png"
alias c='clear && fastfetch'
alias fastfetch='fastfetch --logo-type kitty'
alias ..='cd ..'
alias ...='cd ../..'
alias .3='cd ../../..'
alias .4='cd ../../../..'
alias .5='cd ../../../../..'
alias mkdir='mkdir -p'
alias docker='podman'
alias vc='code'
alias updateBtw='sudo nixos-rebuild switch --flake ~/dotfiles/nixos#nixosBtw'
alias cleanupBtw='sudo nix-collect-garbage -d'

pgstart() {
  local pg_bin="$(dirname "$(readlink -f "$(command -v initdb)")")"
  "$pg_bin/pg_ctl" -D "$HOME/.local/share/postgres/data" \
    -l "$HOME/.local/share/postgres/logfile" \
    -o "-k $HOME/.local/share/postgres/socket" start
}

pgstop() {
  local pg_bin="$(dirname "$(readlink -f "$(command -v initdb)")")"
  "$pg_bin/pg_ctl" -D "$HOME/.local/share/postgres/data" stop
}
