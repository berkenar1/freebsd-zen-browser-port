#!/bin/sh
set -eu

WRKSRC="$1"
shift || true
if [ -z "$WRKSRC" ]; then
  WRKSRC="."
fi

cd "$WRKSRC" || exit 0

# Create or truncate .mozconfig safely
printf "# Auto-generated .mozconfig from Makefile\n" > .mozconfig

# If options were passed as args, use them; otherwise use MOZ_OPTIONS and CONFIGURE_ARGS env vars
if [ "$#" -gt 0 ]; then
  set -- "$@"
else
  set -- $MOZ_OPTIONS $CONFIGURE_ARGS
fi

for opt in "$@"; do
  # write each option on its own ac_add_options line
  printf "ac_add_options %s\n" "$opt" >> .mozconfig
done

# Run mach configure with the environment inherited from Makefile
exec ./mach configure
