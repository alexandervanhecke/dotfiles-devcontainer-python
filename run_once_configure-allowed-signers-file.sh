#!/bin/sh
# run_once_configure-allowed-signers-file.sh
# Trust the key we sign commits with (user.signingkey), so local verification works.
echo "$(git config --get user.email) namespaces=\"git\" \
  $(cat ~/.ssh/id_ed25519_awv-gitlab-authentication-and-signing.pub)" > ~/.ssh/awv_allowed_signers
