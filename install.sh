#!/usr/bin/bash

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
loc="$HOME/.local"
ssh="${SSH_HOME:-$HOME/.ssh}"
backup="${DOTFILES_BACKUP:-$loc/share/dotfiles-backup}"

config_dirs=(
    Code JetBrains Kvantum MangoHud atuin fastfetch
    fcitx5 fish fontconfig kitty maven mpv neovide
    npm nvim opencode systemd wezterm yazi
)
config_files=(starship.toml wgetrc)
local_dirs=(bin "share/applications" "share/fonts")

server_config_dirs=(atuin fastfetch fish npm yazi)
server_config_files=(starship.toml wgetrc)
server_local_dirs=(bin)

step() { printf '\n==> %s\n' "$*"; }
item() { printf '  - %s\n' "$*"; }
skip() { printf '  - skip %s (not found)\n' "$*"; }
done_msg() { printf '  done: %s\n' "$*"; }

usage() {
    cat <<EOF
Usage: install.sh [COMMAND]

Commands:
  install     Install all dotfiles: ssh, config, and local files
  server      Install the server subset:
              config: ${server_config_dirs[*]} ${server_config_files[*]}
              local:  ${server_local_dirs[*]}
              ssh:    src/ssh/*
  backup      Copy the current configuration to $backup
  coverage    Delete the installed configuration from $cfg and $loc
  help, -h    Show this help message

Run without a command to show this help.
EOF
}

ensure_dirs() {
    mkdir -p "$ssh" "$cfg" \
        "$loc"/{bin,opt,share,state,share/gnupg}
}

# copy_tree <src-dir> <dest-dir>: copy each entry, reporting it
copy_tree() {
    local f
    if [[ ! -e "$1" ]]; then
        skip "$1"
        return 0
    fi
    for f in "$1"/*; do
        if [[ ! -e "$f" ]]; then
            skip "$f"
            continue
        fi
        cp -rf "$f" "$2/"
        item "$f -> $2/$(basename -- "$f")"
    done
}

copy_config_dir() { # <dest-root> name...
    local dest="$1"
    shift
    local d
    for d in "$@"; do
        if [[ -e "$root/src/config/$d" ]]; then
            cp -rf "$root/src/config/$d" "$dest/"
            item "src/config/$d -> $dest/$d"
        else
            skip "src/config/$d"
        fi
    done
}

copy_config_file() { # <dest-root> name...
    local dest="$1"
    shift
    local f
    for f in "$@"; do
        if [[ -e "$root/src/config/$f" ]]; then
            cp -rf "$root/src/config/$f" "$dest/"
            item "src/config/$f -> $dest/$f"
        else
            skip "src/config/$f"
        fi
    done
}

copy_local_dir() { # <dest-root> name...
    local dest="$1"
    shift
    local d
    for d in "$@"; do
        if [[ -e "$root/src/local/$d" ]]; then
            cp -rf "$root/src/local/$d" "$dest/"
            item "src/local/$d -> $dest/$d"
        else
            skip "src/local/$d"
        fi
    done
}

fix_yazi() {
    rm -f "${cfg:?}"/yazi/keymap.toml-* "${cfg:?}"/yazi/yazi.toml-*
}

backup_dir() { # <dest-root> name...
    local dest="$1"
    shift
    local d
    for d in "$@"; do
        [[ -e "$cfg/$d" ]] || { skip "$cfg/$d"; continue; }
        cp -rf "$cfg/$d" "$dest/"
        item "$cfg/$d -> $dest/$d"
    done
}

backup_file() { # <dest-root> name...
    local dest="$1"
    shift
    local f
    for f in "$@"; do
        [[ -e "$cfg/$f" ]] || { skip "$cfg/$f"; continue; }
        cp -rf "$cfg/$f" "$dest/"
        item "$cfg/$f -> $dest/$f"
    done
}

backup_local() { # name...
    local d dest
    for d in "$@"; do
        [[ -e "$loc/$d" ]] || { skip "$loc/$d"; continue; }
        dest="$backup/local/$d"
        mkdir -p "$dest"
        cp -rf "$loc/$d/." "$dest/"
        item "$loc/$d -> $dest"
    done
}

do_install() {
    step "install: full configuration"
    item "ssh    -> $ssh"
    item "config -> $cfg"
    item "local  -> $loc"
    ensure_dirs

    step "copy ssh"
    copy_tree "$root/src/ssh" "$ssh"

    step "copy config"
    copy_tree "$root/src/config" "$cfg"

    step "copy local"
    copy_tree "$root/src/local" "$loc"

    fix_yazi
    done_msg "full install complete"
}

do_server() {
    step "server install"
    item "ssh    -> $ssh"
    item "config -> $cfg"
    item "local  -> $loc"
    ensure_dirs

    step "copy config dirs"
    copy_config_dir "$cfg" "${server_config_dirs[@]}"

    step "copy config files"
    copy_config_file "$cfg" "${server_config_files[@]}"

    step "copy local dirs"
    copy_local_dir "$loc" "${server_local_dirs[@]}"

    step "copy ssh"
    copy_tree "$root/src/ssh" "$ssh"

    fix_yazi
    done_msg "server install complete"
}

do_backup() {
    step "backup: current configuration"
    item "destination -> $backup"
    mkdir -p "$backup"/{config,local/{bin,share,state}}

    step "copy config dirs"
    backup_dir "$backup/config" "${config_dirs[@]}"

    step "copy config files"
    backup_file "$backup/config" "${config_files[@]}"

    step "copy local dirs"
    backup_local "${local_dirs[@]}"

    done_msg "backup written to $backup"
}

do_coverage() {
    step "coverage: remove installed configuration"
    local d

    step "remove config dirs"
    for d in "${config_dirs[@]}"; do
        if [[ -e "$cfg/$d" ]]; then
            rm -rf "${cfg:?}/$d"
            item "removed $cfg/$d"
        else
            skip "$cfg/$d"
        fi
    done

    step "remove config files"
    for d in "${config_files[@]}"; do
        if [[ -e "$cfg/$d" ]]; then
            rm -rf "${cfg:?}/$d"
            item "removed $cfg/$d"
        else
            skip "$cfg/$d"
        fi
    done

    step "remove local dirs"
    for d in "${local_dirs[@]}"; do
        if [[ -e "$loc/$d" ]]; then
            rm -rf "${loc:?}/$d"
            item "removed $loc/$d"
        else
            skip "$loc/$d"
        fi
    done

    done_msg "coverage configuration cleared"
}

case "${1:-}" in
install | all)
    do_install
    ;;
server)
    do_server
    ;;
backup)
    do_backup
    ;;
coverage)
    do_coverage
    ;;
help | -h | "")
    usage
    exit 0
    ;;
*)
    echo "Error: unknown command '$1'" >&2
    usage >&2
    exit 1
    ;;
esac
