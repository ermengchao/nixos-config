function is_dark_mode
    if set -q SSH_CONNECTION; and set -q IS_DARK_MODE
        switch $IS_DARK_MODE
            case true
                return 0
            case false
                return 1
        end
    end

    if test "$(gsettings get org.gnome.desktop.interface color-scheme 2> /dev/null)" = "'prefer-dark'"
        set -Ux IS_DARK_MODE true
        return 0
    else
        set -Ux IS_DARK_MODE false
        return 1
    end
    end
