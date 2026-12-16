#!/bin/sh
# run_once_after_atuin-login.sh
# Log in to the atuin sync server on the host with the account and encryption key
# from Bitwarden ("atuin sync server": username, password, key in the notes), so
# this container shares its shell history with the host and the other containers.
# Runs after chezmoi wrote ~/.atuin/config.toml (sync_address); rbw is unlocked
# by the first-login bootstrap. A failure only warns, so the rest of the bootstrap
# still runs; history then stays local. To retry, run this script by hand:
#   sh ~/.local/share/chezmoi/run_once_after_atuin-login.sh
ATUIN="$HOME/.atuin/bin/atuin"
ENTRY="atuin sync server"

if ! ATUIN_USERNAME="$(rbw get --field username "$ENTRY")" \
  || ! ATUIN_PASSWORD="$(rbw get "$ENTRY")" \
  || ! ATUIN_ENCRYPTION_KEY="$(rbw get --field notes "$ENTRY")"; then
  echo "WARNING: could not read \"$ENTRY\" from Bitwarden; atuin history stays local" >&2
  exit 0
fi
export ATUIN_PASSWORD ATUIN_ENCRYPTION_KEY

if "$ATUIN" login -u "$ATUIN_USERNAME" && "$ATUIN" sync; then
  # A daemon started before the login still holds the old key and no session:
  # stop it, so the next command autostarts one with the account key.
  "$ATUIN" daemon stop >/dev/null 2>&1 || true
  echo "atuin: logged in as $ATUIN_USERNAME and synced"
else
  echo "WARNING: atuin login or sync failed; is the server in ~/atuin-server running on the host?" >&2
fi
exit 0
