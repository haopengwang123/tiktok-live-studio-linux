#!/usr/bin/env bash
# Comprueba el entorno que recibe el ejecutable de TikTok desde un editor Electron.
set -euo pipefail

project=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

export XDG_DATA_HOME="$work/data"
export TTLS_PREFIX="$work/prefix"
export TTLS_MMDEVAPI="$work/mmdevapi.dll"
export TTLS_CAPTURE_HELPER="$work/bin/capture"
export TTLS_TEST_APP="$TTLS_PREFIX/drive_c/Program Files/TikTok LIVE Studio/TikTok LIVE Studio Launcher.exe"
export TTLS_TEST_RESULT="$work/launched"
export ELECTRON_RUN_AS_NODE=1
unset HYPRLAND_INSTANCE_SIGNATURE

mkdir -p "$work/bin" "$(dirname "$TTLS_TEST_APP")" "$TTLS_PREFIX/drive_c/windows/system32"
touch "$TTLS_TEST_APP" "$TTLS_MMDEVAPI"
# Sin launcher_config.json no hay una versión instalada que consultar en la red.
printf '#!/bin/sh\nexit 0\n' > "$TTLS_CAPTURE_HELPER"
cat > "$work/bin/umu-run" <<'STUB'
#!/usr/bin/env bash
set -eu
[[ "$1" == "$TTLS_TEST_APP" && "$PWD" == "${TTLS_TEST_APP%/*}" ]]
if [[ -v ELECTRON_RUN_AS_NODE ]]; then
    echo "La aplicación recibió ELECTRON_RUN_AS_NODE" >&2
    exit 1
fi
touch "$TTLS_TEST_RESULT"
STUB
chmod +x "$work/bin/umu-run" "$TTLS_CAPTURE_HELPER"
export PATH="$work/bin:$PATH"

for runtime in "$work/ge" "$XDG_DATA_HOME/tiktok-live-studio/proton"; do
    rm -f "$TTLS_TEST_RESULT"
    PROTONPATH="$runtime" "$project/tiktok-live-studio"
    [[ -f "$TTLS_TEST_RESULT" ]]
done
