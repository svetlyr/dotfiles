# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
  . /etc/bashrc
fi

if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
  PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

export ELECTRON_OZONE_PLATFORM_HINT=wayland

export PS1="\[\e[38;2;41;211;152m\][\u@\h \w]\$ \[\e[0m\]"

source "$HOME/.cargo/env"

# fnm
FNM_PATH="/home/svetly/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  eval "$(fnm env)"
fi

sys-up() {
    if ! command -v dnf &>/dev/null; then
        echo "dnf is not installed."
        return 1
    fi

    if ! command -v flatpak &>/dev/null; then
        echo "flatpak is not installed."
        return 1
    fi

    sudo dnf update -y

    sudo flatpak update -y
}

alias sudo="sudo "
alias v="nvim"
alias hibernate="systemctl hibernate"

eval "$(zoxide init bash --cmd cd)"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"


export JAVA_HOME=/usr/lib/jvm/java-21-openjdk
export PATH=$JAVA_HOME/bin:$PATH

# asdf
# export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"
# . <(asdf completion bash)
