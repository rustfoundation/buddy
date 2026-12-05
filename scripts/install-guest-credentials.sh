#!/usr/bin/env bash
set -Eeuo pipefail

credentials_dir="$HOME/.config/buddy"
credentials_file="$credentials_dir/$1"
program="$2"
shift 2

mkdir -p "$credentials_dir"
chmod 700 "$credentials_dir"
umask 077
cat >"$credentials_file"

source_line="[ ! -r \"$credentials_file\" ] || . \"$credentials_file\""
grep -Fqx "$source_line" "$HOME/.profile" ||
    printf '\n%s\n' "$source_line" >>"$HOME/.profile"

# Long-running processes, such as agent servers, keep the credentials that were
# in their environment when they started and pass them to every command they
# run. This wrapper reads the current credentials file on every run instead, so
# rotated or removed credentials take effect without restarting those
# processes. It relies on ~/.local/bin preceding Homebrew in PATH.
wrapper_dir="$HOME/.local/bin"
mkdir -p "$wrapper_dir"
cat >"$wrapper_dir/$program" <<EOF
#!/usr/bin/env bash
unset $*
$source_line
exec "/home/linuxbrew/.linuxbrew/bin/$program" "\$@"
EOF
chmod +x "$wrapper_dir/$program"
