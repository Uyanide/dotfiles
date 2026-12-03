# ssh with encrypted private keys
# $uy_ssh_keys should be set in a device-specific file or left empty for defaults

set -x -g GPG_TTY (tty)

if test "$UY_ENABLE_GPG_AGENT_SSH" = 1; and test -x "$HOME/.local/scripts/gpg-init"; and type -q gpgconf

    gpg-connect-agent updatestartuptty /bye >/dev/null 2>&1

    function ssh
        if test -t
            GPG_TTY=(tty) gpg-connect-agent updatestartuptty /bye >/dev/null 2>&1
        end
        command ssh $argv
    end
else if test "$UY_USING_SSH_AGENT" = 1
    # avoid entering passphrase every time
    function sshs
        # test if keys are added to ssh-agent
        if not ssh-add -l >/dev/null 2>&1
            ssh-add $uy_ssh_keys
        end
        command ssh $argv
    end
end
