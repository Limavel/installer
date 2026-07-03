#!/bin/bash
set -e

INSTALL_DIR="${HOME}/.local/bin"
BINARY_NAME="limavel"
DOWNLOAD_URL="https://github.com/Limavel/limavel/releases/download/0.9.8/limavel"

# Check macOS
if [ "$(uname -s)" != "Darwin" ]; then
  echo "Error: This installer only supports macOS." >&2
  exit 1
fi

# Check Apple Silicon (aarch64/arm64)
if [ "$(uname -m)" != "arm64" ]; then
  echo "Error: This installer only supports Apple Silicon (arm64) architecture." >&2
  exit 1
fi

# Check curl
if ! command -v curl &> /dev/null; then
  echo "Error: curl is required but not installed." >&2
  exit 1
fi

echo "Installing ${BINARY_NAME}..."

# Download to temp file
TMP_FILE="$(mktemp)"
trap 'rm -f "$TMP_FILE"' EXIT

curl -fsSL "$DOWNLOAD_URL" -o "$TMP_FILE"

# Create install directory if needed
mkdir -p "$INSTALL_DIR"

# Install
chmod +x "$TMP_FILE"
mv "$TMP_FILE" "${INSTALL_DIR}/${BINARY_NAME}"

echo "Successfully installed ${BINARY_NAME} to ${INSTALL_DIR}/${BINARY_NAME}"

# Check if INSTALL_DIR is in PATH
if [[ ":$PATH:" != *":${INSTALL_DIR}:"* ]]; then
  # Detect the user's login shell to show the right instructions
  case "$(basename "${SHELL:-}")" in
    zsh)
      RC_FILE="~/.zshrc"
      ADD_CMD="echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ${RC_FILE} && source ${RC_FILE}"
      ;;
    bash)
      # macOS bash reads ~/.bash_profile for login shells; Linux reads ~/.bashrc
      if [[ "$(uname)" == "Darwin" ]]; then
        RC_FILE="~/.bash_profile"
      else
        RC_FILE="~/.bashrc"
      fi
      ADD_CMD="echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ${RC_FILE} && source ${RC_FILE}"
      ;;
    fish)
      RC_FILE="~/.config/fish/config.fish"
      ADD_CMD="fish_add_path \$HOME/.local/bin"
      ;;
    *)
      RC_FILE="your shell's startup file"
      ADD_CMD="echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ${RC_FILE}"
      ;;
  esac

  echo ""
  echo "Warning: ${INSTALL_DIR} is not in your PATH."
  echo "Add it by running:"
  echo ""
  echo "  ${ADD_CMD}"
  echo ""
fi

echo "Run '${BINARY_NAME}' to get started."
