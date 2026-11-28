#!/bin/bash
# B16: the key names of the C side (runtime_os/nvkeys.h NVK_LIST) and of the compiler (kw_key_names in src/uiwords.niv) must be the same list in the same order.  usage: bash tests/os/key_names_check.sh
P=$(cd "$(dirname "$0")/../.." && pwd)
C=$(grep -v '^#define' "$P/runtime_os/nvkeys.h" | grep -o 'X([A-Za-z0-9]*)' | sed 's/X(\(.*\))/\1/' | tr '\n' ' ')
N=$(awk '/^fn kw_key_names/,/^}/' "$P/src/uiwords.niv" | grep -o '"[A-Za-z0-9]*"' | tr -d '"' | tr '\n' ' ')
if [ "$C" = "$N" ] && [ -n "$C" ]; then echo "ALL OK ($(echo $C | wc -w) keys)"; else echo "DIFFERENT"; echo "C:   $C"; echo "Niv: $N"; exit 1; fi
