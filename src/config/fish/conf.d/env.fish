function has_path
    contains $argv[1] $PATH
end

function append_path
    has_path $argv[1] || set PATH $PATH $argv[1]
end

function prepend_path
    has_path $argv[1] || set PATH $argv[1] $PATH
end

set -gx XDG_CONFIG_HOME "$HOME/.config"
set -gx XDG_CACHE_HOME "$HOME/.cache"
set -gx XDG_DATA_HOME "$HOME/.local/share"
set -gx XDG_STATE_HOME "$HOME/.local/state"

# pnpm
if type -q pnpm
    set -q PNPM_HOME || set -gx PNPM_HOME "$HOME/.local/share/pnpm"
    prepend_path "$PNPM_HOME"
end

# npm
if type -q npm
    set -gx NPM_CONFIG_USERCONFIG "$XDG_CONFIG_HOME/npm/npmrc"
    prepend_path "$XDG_DATA_HOME/npm/bin"
end

# postgres sql
if type -q postgres
    set -gx PSQLRC "$XDG_CONFIG_HOME/pg/psqlrc"
    set -gx PSQL_HISTORY "$XDG_STATE_HOME/psql_history"
    set -gx PGPASSFILE "$XDG_CONFIG_HOME/pg/pgpass"
    set -gx PGSERVICEFILE "$XDG_CONFIG_HOME/pg/pg_service.conf"
end

# fcitx 5
if test "$XDG_SESSION_TYPE" != wayland
    set -gx GTK_IM_MODULE fcitx
else
    if test "$XDG_SESSION_DESKTOP" != KDE
        set -gx QT_IM_MODULE fcitx
    end
end
set -gx XMODIFIERS @im=fcitx
set -gx SDL_IM_MODULE fcitx
set -gx INPUT_METHOD fcitx
set -gx GLFW_IM_MODULE ibus
# set -gx QT_WAYLAND_TEXT_INPUT_PROTOCOL zwp_text_input_v3

# etc
set -gx ANDROID_USER_HOME "$XDG_DATA_HOME/android"
set -gx ANDROID_HOME "$XDG_DATA_HOME/android-sdk"
set -gx ANDROID_SDK_ROOT "$ANDROID_HOME"
set -gx PYTHONPYCACHEPREFIX "$XDG_CACHE_HOME/python"
set -gx WECHAT_DATA_DIR "$XDG_DATA_HOME/wechat"
set -gx W3M_DIR "$XDG_STATE_HOME/w3m"
set -gx WGETRC "$XDG_CONFIG_HOME/wgetrc"
set -gx GTK_RC_FILES "$XDG_CONFIG_HOME/gtk-1.0/gtkrc"
set -gx GTK2_RC_FILES "$XDG_CONFIG_HOME/gtk-2.0/gtkrc"
set -gx TS3_CONFIG_DIR "$XDG_CONFIG_HOME/ts3client"
set -gx TERM xterm-256color
set -gx EDITOR nvim
set -gx QQ_FIX_MAC 1
set -gx DISCORD_USER_DATA_DIR "$XDG_DATA_HOME"
set -gx GNUPGHOME "$XDG_DATA_HOME/gnupg"
set -gx PYTHONUSERBASE "$XDG_DATA_HOME/python"

# cuda
set -Ux PATH /opt/cuda/bin $PATH
set -gx CUDA_CACHE_PATH "$XDG_CACHE_HOME/nv"
set -Ux LD_LIBRARY_PATH /opt/cuda/lib64 $LD_LIBRARY_PATH

# node
set -gx NODE_REPL_HISTORY "$XDG_DATA_HOME/node_repl_history"

# history
set -gx HISTFILE "$XDG_STATE_HOME/bash/history"
set -gx MYSQL_HISTFILE "$XDG_STATE_HOME/mysql/history"
set -gx SQLITE_HISTORY "$XDG_STATE_HOME/sqlite/history"
set -gx PYTHON_HISTORY "$XDG_STATE_HOME/python/history"

# java
set -gx JAVA_HOME (readlink -f /usr/bin/java | string replace "/bin/java" "")
set -gx _JAVA_OPTIONS "-Dlanguageserver.boot.symbolCacheDir=$XDG_CACHE_HOME/sts4/symbolCache -Djava.util.prefs.userRoot=$XDG_CONFIG_HOME/java"
set -gx M2_HOME /usr/share/java/maven
set -gx MAVEN_OPTS "-Dmaven.repo.local="$XDG_DATA_HOME"/maven/repository"
set -gx MAVEN_ARGS "--settings $XDG_CONFIG_HOME/maven/settings.xml"
set -gx KOTLIN_HOME /usr/share/kotlin
set -gx GRADLE_USER_HOME "$XDG_DATA_HOME/gradle"

# omp: keep state under XDG
set -gx PI_CONFIG_DIR ".local/share/omp"

# go
set -gx GOPATH "$XDG_DATA_HOME/go"
set -gx GOBIN "$GOPATH/bin"

# rust
set -gx RUSTUP_HOME "$XDG_DATA_HOME/rustup"
set -gx CARGO_HOME "$XDG_DATA_HOME/cargo"

if type -q rustup
    prepend_path "$CARGO_HOME/bin"
end

if type -q wine
    mkdir -p "$XDG_DATA_HOME/wineprefixes"
    set -gx WINEPREFIX "$XDG_DATA_HOME/wineprefixes/default"
end

# redis
set -gx REDISCLI_HISTFILE "$XDG_DATA_HOME/redis/rediscli_history"
set -gx REDISCLI_RCFILE "$XDG_CONFIG_HOME/redis/redisclirc"

# dotnet
set -gx DOTNET_CLI_HOME "$XDG_DATA_HOME/dotnet"

# set -gx __GL_SHADER_DISK_CACHE_SKIP_CLEANUP 1
# set -gx __GL_SHADER_DISK_CACHE_SIZE 34359738368
# set -gx __GL_THREADED_OPTIMIZATIONS 1

prepend_path "$HOME/.local/bin"
prepend_path "$GOBIN"
prepend_path "$ANDROID_HOME/cmdline-tools/latest/bin"
prepend_path "$ANDROID_HOME/platform-tools"
prepend_path "$ANDROID_HOME/emulator"
