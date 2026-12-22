source "$HOME/.config/shell/profile"

# start the ssh agent keychain once per login shell; interactive shells
# inherit SSH_AUTH_SOCK
if [[ -z "$SSH_AUTH_SOCK" ]]; then
  if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    eval "$(keychain add --eval --immediate --nocolor --quick --quiet --ignore-missing --absolute --dir ${XDG_RUNTIME_DIR}/keychain id_ed25519_codeberg id_ed25519_github)"
  elif [[ "$OSTYPE" == "darwin"* ]]; then
    ssh-add --apple-load-keychain -q
  fi
fi
