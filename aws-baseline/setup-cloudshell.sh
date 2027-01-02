#!/usr/bin/env bash
# Installs the two Lab 3 tools inside AWS CloudShell. Changes nothing in the AWS account.
#
# Big files go in /tmp because CloudShell's saved home folder is only 1 GB and the AWS
# provider alone needs about 780 MB. /tmp is emptied when the session ends, so run this
# again each time you come back. Your state file and scan results stay in the home folder.
set -euo pipefail

TOFU_VERSION="1.13.13"
PROWLER_VERSION="5.55.0"
TOOLS=/tmp/lab3-tools
mkdir -p "$TOOLS/bin" "$TOOLS/uv-cache" "$TOOLS/uv-tools" "$TOOLS/python"

case "$(uname -m)" in
  x86_64)  arch=amd64 ;;
  aarch64) arch=arm64 ;;
  *) echo "Unknown processor type: $(uname -m)" >&2; exit 1 ;;
esac

echo "OpenTofu $TOFU_VERSION"
base="https://github.com/opentofu/opentofu/releases/download/v${TOFU_VERSION}"
zip="tofu_${TOFU_VERSION}_linux_${arch}.zip"
cd "$TOOLS"
curl --fail --silent --show-error --location --remote-name "$base/$zip"
curl --fail --silent --show-error --location --remote-name "$base/tofu_${TOFU_VERSION}_SHA256SUMS"
grep " ${zip}\$" "tofu_${TOFU_VERSION}_SHA256SUMS" | sha256sum --check -
unzip -o -q "$zip" tofu -d bin

echo "Prowler $PROWLER_VERSION"
export UV_CACHE_DIR="$TOOLS/uv-cache" UV_TOOL_DIR="$TOOLS/uv-tools" UV_TOOL_BIN_DIR="$TOOLS/bin" UV_PYTHON_INSTALL_DIR="$TOOLS/python"
python3 -m venv "$TOOLS/uv-venv" && "$TOOLS/uv-venv/bin/pip" install --quiet --disable-pip-version-check uv
PATH="$TOOLS/uv-venv/bin:$PATH"
uv tool install --quiet --force --python 3.12 "prowler==${PROWLER_VERSION}"

cat > "$TOOLS/env" <<ENV
export PATH="$TOOLS/bin:\$HOME/.local/bin:\$PATH"
export TF_DATA_DIR="$TOOLS/tofu-data"
ENV

"$TOOLS/bin/tofu" version | head -1
"$TOOLS/bin/prowler" --version
echo "Ready. Now run:  source $TOOLS/env"
