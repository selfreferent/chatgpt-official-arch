#!/usr/bin/env bash
# SPDX-License-Identifier: 0BSD
# Only run in a disposable CI container.
set -euo pipefail
package=$(<"$1")
pacman -U --noconfirm -- "$package"
pacman -Qkk chatgpt-official-bin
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
