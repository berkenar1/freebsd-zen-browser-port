#!/bin/sh
set -eu

WRKSRC="$1"
if [ -z "$WRKSRC" ]; then
  WRKSRC="."
fi

cd "$WRKSRC" || exit 0
exec ./mach build
