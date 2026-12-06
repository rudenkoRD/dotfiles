function waydroid-profile --description "Switch between Waydroid userdata profiles (game accounts, installs, etc.)"
    set -l PROFILES_DIR "$HOME/.local/share/waydroid-profiles"
    mkdir -p $PROFILES_DIR

    set -l cmd $argv[1]
    set -l name $argv[2]

    switch $cmd
        case current
            __wp_current
        case list ls
            __wp_list
        case save
            __wp_save $name
        case switch sw
            __wp_switch $name
        case new clone
            __wp_new $name
        case delete rm
            __wp_delete $name
        case '' help -h --help
            __wp_help
        case '*'
            echo "waydroid-profile: unknown command '$cmd'" >&2
            __wp_help >&2
            return 1
    end
end

function __wp_help
    echo "Usage: waydroid-profile <command> [args]"
    echo
    echo "Commands:"
    echo "  current             Show the currently active profile"
    echo "  list                List all profiles (active + saved)"
    echo "  save <name>         Label the current Waydroid data dir as profile <name>"
    echo "                      (run this once to register your existing setup)"
    echo "  switch <name>       Stop Waydroid, swap in profile <name>, restart"
    echo "  new <name>          Clone the active profile into <name> and switch to it"
    echo "  delete <name>       Delete a saved (non-active) profile"
    echo
    echo "Layout:"
    echo "  Active profile  → ~/.local/share/waydroid/data"
    echo "  Saved profiles  → ~/.local/share/waydroid-profiles/<name>"
    echo "  Active label    → ~/.local/share/waydroid-profiles/.current"
end

function __wp_current
    set -l STATE_FILE "$HOME/.local/share/waydroid-profiles/.current"
    if test -f $STATE_FILE
        cat $STATE_FILE
    else
        return 1
    end
end

function __wp_list
    set -l DATA_DIR "$HOME/.local/share/waydroid/data"
    set -l PROFILES_DIR "$HOME/.local/share/waydroid-profiles"
    set -l cur (__wp_current 2>/dev/null)

    if test -n "$cur"
        echo "* $cur (active)"
    else if test -d $DATA_DIR
        echo "* (unsaved active data — run 'waydroid-profile save <name>')"
    end

    for p in $PROFILES_DIR/*/
        set -l n (basename $p)
        test "$n" = "$cur"; and continue
        echo "  $n"
    end
end

function __wp_validate_name
    set -l n $argv[1]
    if test -z "$n"
        echo "error: profile name required" >&2
        return 1
    end
    if string match -qr '[/[:space:]]|^\.' -- $n
        echo "error: invalid profile name '$n' (no slashes, spaces, or leading dots)" >&2
        return 1
    end
end

function __wp_stop
    if waydroid status 2>/dev/null | string match -qr 'Session:\s*RUNNING'
        echo "[wp] stopping waydroid session..."
        waydroid session stop
    end
    echo "[wp] stopping waydroid-container service (sudo)..."
    sudo systemctl stop waydroid-container
    or return 1
end

function __wp_start
    echo "[wp] starting waydroid-container service (sudo)..."
    sudo systemctl start waydroid-container
    or return 1
    echo "[wp] starting waydroid session in background..."
    waydroid session start >/dev/null 2>&1 &
    disown
end

function __wp_save
    set -l DATA_DIR "$HOME/.local/share/waydroid/data"
    set -l PROFILES_DIR "$HOME/.local/share/waydroid-profiles"
    set -l STATE_FILE "$PROFILES_DIR/.current"
    set -l name $argv[1]

    __wp_validate_name $name; or return 1
    if test -f $STATE_FILE
        echo "error: active profile already labeled '"(cat $STATE_FILE)"' — use 'switch' or 'new'" >&2
        return 1
    end
    if test -e "$PROFILES_DIR/$name"
        echo "error: profile '$name' already exists" >&2
        return 1
    end
    if not test -d $DATA_DIR
        echo "error: $DATA_DIR does not exist — has Waydroid initialized yet?" >&2
        return 1
    end

    echo $name >$STATE_FILE
    echo "[wp] labeled current data as profile '$name' (no data moved)"
end

function __wp_switch
    set -l DATA_DIR "$HOME/.local/share/waydroid/data"
    set -l PROFILES_DIR "$HOME/.local/share/waydroid-profiles"
    set -l STATE_FILE "$PROFILES_DIR/.current"
    set -l name $argv[1]

    __wp_validate_name $name; or return 1
    if not test -d "$PROFILES_DIR/$name"
        echo "error: no profile '$name' (run 'waydroid-profile list')" >&2
        return 1
    end

    set -l cur (__wp_current 2>/dev/null)
    if test "$cur" = "$name"
        echo "already on profile '$name'"
        return 0
    end
    if test -z "$cur"
        echo "error: active data is unsaved — run 'waydroid-profile save <name>' first" >&2
        return 1
    end
    if test -e "$PROFILES_DIR/$cur"
        echo "error: $PROFILES_DIR/$cur already exists; cannot archive active data into it" >&2
        return 1
    end

    sudo -v; or return 1
    __wp_stop; or return 1

    echo "[wp] archiving active '$cur' → $PROFILES_DIR/$cur"
    mv $DATA_DIR "$PROFILES_DIR/$cur"
    or begin; echo "error: failed to archive active data" >&2; return 1; end

    echo "[wp] activating profile '$name'..."
    mv "$PROFILES_DIR/$name" $DATA_DIR
    or begin
        echo "error: failed to activate '$name' — rolling back" >&2
        mv "$PROFILES_DIR/$cur" $DATA_DIR
        return 1
    end

    echo $name >$STATE_FILE
    __wp_start
    echo "[wp] now on profile '$name'"
end

function __wp_new
    set -l DATA_DIR "$HOME/.local/share/waydroid/data"
    set -l PROFILES_DIR "$HOME/.local/share/waydroid-profiles"
    set -l STATE_FILE "$PROFILES_DIR/.current"
    set -l name $argv[1]

    __wp_validate_name $name; or return 1
    if test -e "$PROFILES_DIR/$name"
        echo "error: profile '$name' already exists" >&2
        return 1
    end

    set -l cur (__wp_current 2>/dev/null)
    if test -z "$cur"
        echo "error: active data is unsaved — run 'waydroid-profile save <name>' first" >&2
        return 1
    end
    if test -e "$PROFILES_DIR/$cur"
        echo "error: $PROFILES_DIR/$cur already exists; refusing to overwrite" >&2
        return 1
    end

    sudo -v; or return 1
    __wp_stop; or return 1

    echo "[wp] cloning active data → $PROFILES_DIR/$name (sudo cp -a --reflink=auto)..."
    sudo cp -a --reflink=auto $DATA_DIR "$PROFILES_DIR/$name"
    or begin; echo "error: clone failed" >&2; return 1; end

    echo "[wp] archiving active '$cur' → $PROFILES_DIR/$cur"
    mv $DATA_DIR "$PROFILES_DIR/$cur"
    or begin; echo "error: failed to archive active data" >&2; return 1; end

    echo "[wp] activating fresh clone '$name'..."
    mv "$PROFILES_DIR/$name" $DATA_DIR
    or begin
        echo "error: failed to activate clone — rolling back" >&2
        mv "$PROFILES_DIR/$cur" $DATA_DIR
        return 1
    end

    echo $name >$STATE_FILE
    __wp_start
    echo "[wp] cloned '$cur' → '$name' and switched to it"
end

function __wp_delete
    set -l PROFILES_DIR "$HOME/.local/share/waydroid-profiles"
    set -l name $argv[1]

    __wp_validate_name $name; or return 1
    set -l cur (__wp_current 2>/dev/null)
    if test "$name" = "$cur"
        echo "error: cannot delete active profile '$name' — switch away first" >&2
        return 1
    end
    if not test -d "$PROFILES_DIR/$name"
        echo "error: no profile '$name'" >&2
        return 1
    end

    read -P "Delete profile '$name'? This cannot be undone. [y/N] " ans
    if test "$ans" != y -a "$ans" != Y
        echo "aborted"
        return 1
    end
    sudo -v; or return 1
    sudo rm -rf "$PROFILES_DIR/$name"
    echo "[wp] deleted '$name'"
end
