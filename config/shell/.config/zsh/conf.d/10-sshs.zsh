# ssh with encrypted private keys
# $uy_ssh_keys should be set in a device-specific file or left empty for defaults

if (( $+commands[gpg] )); then
    export GPG_TTY=$TTY
fi

if [[ "${UY_ENABLE_GPG_AGENT_SSH:-0}" = "1" ]] &&
   [[ -x "$HOME/.local/scripts/gpg-init" ]] && (( $+commands[gpgconf] )); then
    # Ensure gpg-agent is aware of the current tty (for passphrase prompts)
    # This line is for git/scp/etc.
    gpg-connect-agent updatestartuptty /bye > /dev/null 2>&1

    ssh() {
        # Ensure the current tty is always the "current" tty
        if [[ -t 0 ]]; then
            GPG_TTY=$TTY gpg-connect-agent updatestartuptty /bye >/dev/null 2>&1
        fi
        command ssh "$@"
    }

elif [[ "${UY_USING_SSH_AGENT:-0}" = "1" ]]; then
    sshs() {
        if ! ssh-add -l &>/dev/null; then
            if [[ -n "${uy_ssh_keys[*]}" ]]; then
                ssh-add "${uy_ssh_keys[@]}"
            else
                ssh-add
            fi
        fi
        command ssh "$@"
    }
fi
