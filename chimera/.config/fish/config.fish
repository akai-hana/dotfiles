# akai's fish config! :>
# fastfetch

alias sudo "doas"

fish_vi_key_bindings

set -gx PATH $PATH $HOME/.cargo/bin
set -gx PATH $PATH $HOME/.local/bin

### MY HORRENDOUS LIST OF ABBREVIATIONS ###  

# system

abbr cd- "cd -"
abbr ll "ls -l"
abbr lla "ls -la"

## package management (chimera/alpine)
abbr get   "doas apk add"
abbr nix   "nix --quiet"
abbr net   "nix --quiet profile add"
abbr unnet "nix --quiet profile remove"
abbr nixupd "nix profile upgrade --all --impure"

abbr seget "doas apk search"
abbr unget "doas apk del"
abbr upd   "doas apk update; doas apk upgrade --prune"

### TODO: make some functions to make them distro-aware and agnostic

## calls
abbr reboot   "doas reboot"
abbr poweroff "doas poweroff"
abbr quitw    "doas poweroff"

# file operations

## shortcuts
abbr sx "startx"
abbr d  "cd"
abbr q  "exit"
abbr ff "fastfetch"
# abbr us "setxkbmap -layout us -option caps:swapescape -option altwin:swap_lalt_lwin"
# abbr es "setxkbmap -layout es -option caps:swapescape -option altwin:swap_lalt_lwin"
 abbr us "setxkbmap -layout us -option"
 abbr es "setxkbmap -layout es -option"

## overrides
# NOTE: do not wrap mv/cp/rm/ln/make in doas. Running them as root creates
# root-owned files inside your home directory (e.g. .git, .opencode and
# build artifacts) which then need a manual chown after every reboot.
# Type "doas" explicitly for the rare operation that really needs it.
# vpn-exec.sh/vpn-run.sh now drop back to your user inside the VPN namespace;
# use vpn-root.sh only for commands that genuinely need root.
abbr mkdir "mkdir -p"
abbr btop  "btop --force-utf"
abbr sed   "sed -i ''"
abbr rmr   "rm -r"
abbr rmrf  "rm -rf"

## utilities
# safe recursive ownership repair: skips rootless container storage and
# root-owned files such as /etc/doas.conf, which a raw chown would break
abbr own       "doas ~/eudaimonia/scripts/fix-ownership.sh"
abbr suckstall "doas bmake clean install" # sorry but i love the name

alias bak "~/eudaimonia/scripts/bak.sh"

## ls/eza
set -g EZA_FULL   "eza --color=always --icons=always --classify=always"
set -g EZA_SIMPLE "$EZA_FULL --no-permissions --no-user --no-time --no-filesize"

alias e  "$EZA_SIMPLE"
alias fe "$EZA_FULL"

alias fls "$EZA_FULL"

alias l   "$EZA_SIMPLE -l"
alias fl  "$EZA_FULL -l"
alias a   "$EZA_SIMPLE -a"
alias fa  "$EZA_FULL -a"
alias la  "$EZA_SIMPLE -la"
alias fla "$EZA_FULL -la"

abbr symlinks "grep -i '\->'" # little hack: pipe eza into this to filter by symlinks
                              # (theres probably a better way to do this but whatever)

# git
abbr ga   "git add"
abbr ga.  "git add ."
abbr gc   "git commit"
abbr gcl  "git clone"
abbr gcm  "git commit -m"
abbr gca "git commit --amend"
abbr gcam "git commit --amend -m"
abbr gcan "git commit --amend --no-edit"
abbr gp   "git push"
abbr gpo  "git push origin"
abbr gpdo "git push --delete origin"
abbr gpf  "git push --force"
abbr gpfl "git push --force-with-lease"
abbr gpof "git push --origin main --force"
abbr gl   "git pull"
abbr grr  "git rebase --committer-date-is-author-date -i --root"
abbr gri  "git rebase --committer-date-is-author-date -i"
abbr gra  "git rebase --abort"
abbr grc  "git rebase --continue"
abbr gret "git rebase --edit-todo"
abbr gba  "git branch -a"
abbr gb   "git branch"
abbr gch  "git checkout"
abbr gchb "git checkout -b"
abbr gbd  "git branch -d"
abbr gbm  "git branch -m"
abbr gcfd "git clean -fd"
abbr gf   "git fetch"
abbr gfo  "git fetch origin"
abbr gfp  "git fetch --prune"
abbr grir "git rebase -i --root"
abbr -a gmm "set -l b (git branch --show-current); git push origin \$b; git checkout main; git merge \$b; git push origin main; git push origin --delete \$b; git branch -d \$b"
abbr gs  "git stash"
abbr gsp "git stash pop"
abbr gsd "git stash drop"
abbr vpn "doas ip netns exec vpn-ns openvpn --config ~/vpn/"

alias github "https://github.com"
alias gitlab "https://gitlab.com"

abbr rngrep "grep -Rni"

# Zig
# abbr zb "zig build -Drelease=true --color on --error-style minimal -freference-trace=0"
# abbr zbd "zig build -Drelease=false --color on --error-style minimal -freference-trace=0"

abbr zb "zig build"
abbr zbd "zig build"

abbr zv  "zig version"
abbr zbr "zig build run"

# Vim
abbr v "vim"

# config shortcuts
## x11
abbr xinitrc    "vim ~/.xinitrc"
abbr xprofile   "vim ~/.xprofile"
abbr xresources "vim ~/.xresources"

## tools
abbr vimrc    "vim ~/.vimrc"
abbr fishconf "vim ~/.config/fish/config.fish"
abbr ghosconf "vim ~/.config/ghostty/config"
abbr hanaconf "vim ~/.config/hana/config.toml"
abbr hanabinds "vim ~/.config/hana/binds.toml"
abbr hanakai "vim ~/.config/hana/themes/akai.toml"

# ZVM
set -gx ZVM_INSTALL "$HOME/.zvm/self"
set -gx PATH $PATH "$HOME/.zvm/bin"
set -gx PATH $PATH "$ZVM_INSTALL/"
if test -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
    source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
end
if test -e /nix/var/nix/profiles/default/etc/profile.d/nix.fish
    source /nix/var/nix/profiles/default/etc/profile.d/nix.fish
end

# Some Nix profiles export a glibc/wayland LD_LIBRARY_PATH that breaks system
# binaries (vulkaninfo, flatpak, powerprofilesctl).  Keep it out of ordinary
# shells; `nix develop` / `nix shell` set IN_NIX_SHELL and keep their own env.
if not set -q IN_NIX_SHELL
    set -e LD_LIBRARY_PATH
    set -e LD_PRELOAD
end

# Pi
fish_add_path "$HOME/.local/bin"

function yazi
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file="$tmp"
    if set cwd (command cat -- "$tmp"); and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
        cd -- "$cwd"
    end
    rm -f -- "$tmp"
end
