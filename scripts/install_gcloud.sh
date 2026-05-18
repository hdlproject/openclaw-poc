#!/usr/bin/env bash
set -euo pipefail

# Install Google Cloud SDK (gcloud)
# Supports macOS and Linux (x86_64 and arm64)

GCLOUD_VERSION="${GCLOUD_VERSION:-latest}"

detect_os() {
  case "$(uname -s)" in
    Darwin) echo "darwin" ;;
    Linux)  echo "linux"  ;;
    *)      echo "Unsupported OS: $(uname -s)" >&2; exit 1 ;;
  esac
}

detect_arch() {
  case "$(uname -m)" in
    x86_64)          echo "x86_64"  ;;
    arm64 | aarch64) echo "arm"     ;;
    *)               echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
  esac
}

install_gcloud() {
  local os arch archive url install_dir

  os=$(detect_os)
  arch=$(detect_arch)
  install_dir="${HOME}/.local/share/google-cloud-sdk"

  if command -v gcloud &>/dev/null; then
    echo "gcloud is already installed: $(gcloud --version | head -1)"
    exit 0
  fi

  if [ "$GCLOUD_VERSION" = "latest" ]; then
    # Resolve the latest version from the public release notes manifest
    GCLOUD_VERSION=$(curl -fsSL "https://dl.google.com/dl/cloudsdk/channels/rapid/components-2.json" \
      | grep -o '"version": "[0-9.]*"' | head -1 | grep -o '[0-9.]*')
  fi

  archive="google-cloud-cli-${GCLOUD_VERSION}-${os}-${arch}.tar.gz"
  url="https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/${archive}"

  echo "Downloading Google Cloud SDK ${GCLOUD_VERSION} for ${os}/${arch}..."
  curl -fsSL "${url}" -o "/tmp/${archive}"

  echo "Extracting to ${install_dir}..."
  mkdir -p "${install_dir}"
  tar -xzf "/tmp/${archive}" --strip-components=1 -C "${install_dir}"
  rm -f "/tmp/${archive}"

  echo "Running installer..."
  "${install_dir}/install.sh" --quiet --usage-reporting=false

  # Add to PATH for the current session
  export PATH="${install_dir}/bin:${PATH}"

  # Persist PATH in shell config
  local path_line='export PATH="$HOME/.local/share/google-cloud-sdk/bin:$PATH"'
  local shell_rc
  if [ -n "${ZSH_VERSION:-}" ] || [ "$(basename "${SHELL:-}")" = "zsh" ]; then
    shell_rc="${HOME}/.zshrc"
  else
    shell_rc="${HOME}/.bashrc"
  fi

  if ! grep -qF 'google-cloud-sdk/bin' "${shell_rc}" 2>/dev/null; then
    echo "" >> "${shell_rc}"
    echo "# Added by install_gcloud.sh" >> "${shell_rc}"
    echo "${path_line}" >> "${shell_rc}"
    echo "Added gcloud to PATH in ${shell_rc}"
  else
    echo "PATH entry already present in ${shell_rc}, skipping."
  fi

  echo ""
  echo "Google Cloud SDK ${GCLOUD_VERSION} installed successfully."
  echo "Run 'source ${shell_rc}' or restart your shell to update PATH."
  echo "Then authenticate with: gcloud auth login"
}

install_gcloud
