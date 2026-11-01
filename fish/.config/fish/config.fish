if status is-interactive
# Commands to run in interactive sessions can go here
set -U fish_greeting ""
set -Ux EDITOR nvim

starship init fish | source

# Replace ls with eza and add standard icons/group directories
alias eza="eza --icons --group-directories-first"
abbr -a ls eza
abbr -a la eza -a 
abbr -a ll eza -lh
abbr -a llg eza -lh --git
abbr -a lll eza -lha
abbr -a lllg eza -lha --git

abbr -a .. cd ..
abbr -a ... cd ../..
abbr -a mk mkdir -p
abbr -a ports sudo ss -tulnp
abbr -a df df -h

# package actions
abbr -a in sudo pacman -S
abbr -a remove sudo pacman -R
abbr -a upd sudo pacman -Syu

# git actions
abbr -a ga git add
abbr -a gaa git add --all
abbr -a gca git commit -am
abbr -a gcm git commit -m
abbr -a gp git push
abbr -a gs git status
abbr -a gloga git log --oneline --decorate --graph --all

abbr -a gcl git clone
abbr -a gpl git pull
abbr -a gco git checkout
abbr -a gcob git checkout -b
abbr -a gl git log
abbr -a glg git log --graph
abbr -a gcn! git commit -v --amend --no-edit

# terminal app shorthands
abbr -a ff fastfetch
abbr -a r ranger
abbr -a n nvim
abbr -a sdn sudo shutdown -h now

# GPU status at a glance
abbr -a gpu nvidia-smi --query-gpu=index,name,utilization.gpu,memory.used,memory.total,temperature.gpu --format=csv,noheader

# Watch training loss
function watchloss
    tail -f logs/*.log | grep --line-buffered "loss"
end

# Kill all python training processes
abbr -a killtr pkill -f "python.*train" 

# Quick virtual env activate
abbr -a viract source .venv/bin/activate

# Open shortcut file for fish shell config
abbr -a ae nvim ~/.config/fish/config.fish

# See big files and folders in current dir
abbr -a bigf 'du -sh * | sort -h'

# show all currently running services
abbr -a ser 'sudo systemctl list-units --type=service --state=running --no-pager'

# find files and preview them
abbr -a fb 'fzf --preview "bat --color=always {}"'

# find all running dockers, preview list and inspect each
abbr -a fd 'sudo docker ps -a | fzf --preview "docker preview {1}"'
end

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
if test -f /home/pruth/miniconda3/bin/conda
    eval /home/pruth/miniconda3/bin/conda "shell.fish" "hook" $argv | source
else
    if test -f "/home/pruth/miniconda3/etc/fish/conf.d/conda.fish"
        . "/home/pruth/miniconda3/etc/fish/conf.d/conda.fish"
    else
        set -x PATH "/home/pruth/miniconda3/bin" $PATH
    end
end
# <<< conda initialize <<<

# pnpm
set -gx PNPM_HOME '/home/pruth/.local/share/pnpm'
if not string match -q -- "$PNPM_HOME/bin" $PATH
  set -gx PATH "$PNPM_HOME/bin" $PATH
end
# pnpm end

# >>>>> tmuxifier start
# add tmuxifier bin to PATH for availablity
set -gx PATH "/home/pruth/.tmuxifier/bin" $PATH

# tmux setup initialize
if command -q tmuxifier
    eval (tmuxifier init - fish)
end
# <<<<< tmuxifier end

# >>>>>>>>>>>>> GO path initialization
# Set the new Go path to a hidden directory
set -x GOPATH $HOME/.local/share/go

# Add the Go bin directory to your PATH if it isn't already there
fish_add_path $GOPATH/bin
# <<<<<<<<<<<<< END GO path init

# add Vite+ env var and command availability
source "/home/pruth/.config/vite-plus/env.fish"

# add Cargo to my path to indetify and use cargo built exe as CLI app/tool
fish_add_path ~/.cargo/bin

