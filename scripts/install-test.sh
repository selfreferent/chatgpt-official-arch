#!/usr/bin/env bash
# SPDX-License-Identifier: 0BSD
# Only run in a disposable CI container.
set -euo pipefail
package=$(<"$1")
# Minimal CI images exclude documentation. Test a full desktop installation.
[[ ${GITHUB_ACTIONS:-} == true ]] || exit 1
config=$(mktemp)
trap 'rm -f "$config"' EXIT
sed -E '/^[[:space:]]*NoExtract[[:space:]]*=/d' /etc/pacman.conf > "$config"
pacman --config "$config" -U --noconfirm -- "$package"
pacman --config "$config" -Qkk chatgpt-official-bin
test -s /usr/share/doc/chatgpt-official-bin/third-party-notices
test -x /usr/bin/chatgpt
test -x /usr/lib/chatgpt/ChatGPT
grep -Eq '^MimeType=(.*;)?x-scheme-handler/codex;' /usr/share/applications/chatgpt.desktop
if ! output=$(ldd /usr/lib/chatgpt/ChatGPT) || grep -F 'not found' <<< "$output"; then
    printf '%s\n' "$output" >&2
    exit 1
fi
pacman -R --noconfirm chatgpt-official-bin
test ! -L /usr/bin/chatgpt
test ! -e /usr/lib/chatgpt/ChatGPT
