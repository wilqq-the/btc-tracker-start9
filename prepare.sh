#!/bin/bash
# BTC Tracker - Start9 Build Environment Setup
# Sets up all dependencies needed to build the .s9pk package on Debian/Ubuntu

set -e

echo "==========================================="
echo " BTC Tracker - Start9 Build Setup"
echo "==========================================="
echo ""

# -------------------------------------------------------
# OS check
# -------------------------------------------------------
if [ ! -f /etc/debian_version ]; then
    echo "Warning: designed for Debian/Ubuntu. Adjust package manager commands as needed."
fi

# -------------------------------------------------------
# System packages
# -------------------------------------------------------
echo "Installing system packages..."
sudo apt-get update -qq
sudo apt-get install -y \
    build-essential \
    openssl \
    libssl-dev \
    libc6-dev \
    clang \
    libclang-dev \
    ca-certificates \
    curl \
    wget \
    git

echo "Git: $(git --version)"

# -------------------------------------------------------
# yq (YAML processor - required by Makefile)
# -------------------------------------------------------
if ! command -v yq &>/dev/null; then
    echo "Installing yq..."
    if command -v snap &>/dev/null; then
        sudo snap install yq
    else
        YQ_VER=$(curl -s https://api.github.com/repos/mikefarah/yq/releases/latest \
            | grep tag_name | cut -d'"' -f4)
        wget -qO /tmp/yq \
            "https://github.com/mikefarah/yq/releases/download/${YQ_VER}/yq_linux_amd64"
        sudo mv /tmp/yq /usr/local/bin/yq
        sudo chmod +x /usr/local/bin/yq
    fi
fi
echo "yq: $(yq --version)"

# -------------------------------------------------------
# Docker
# -------------------------------------------------------
if ! command -v docker &>/dev/null; then
    echo "Installing Docker..."
    curl -fsSL https://get.docker.com | bash
    sudo usermod -aG docker "$USER"
    echo "Docker installed. You may need to re-login for group changes to take effect."
else
    echo "Docker: $(docker --version)"
fi

# -------------------------------------------------------
# Docker Buildx (required for multi-arch builds)
# -------------------------------------------------------
if ! docker buildx version &>/dev/null; then
    echo "Installing Docker Buildx..."
    docker buildx install
fi
docker buildx create --use --name btc-tracker-builder 2>/dev/null || true
echo "Docker Buildx: $(docker buildx version | head -n1)"

# Enable cross-arch emulation on x86 hosts
if [ "$(uname -m)" != "aarch64" ] && [ "$(uname -m)" != "arm64" ]; then
    echo "Enabling cross-architecture emulation (QEMU)..."
    docker run --privileged --rm tonistiigi/binfmt --install all 2>/dev/null || true
fi

# -------------------------------------------------------
# Rust + Cargo (required for start-sdk)
# -------------------------------------------------------
if ! command -v cargo &>/dev/null; then
    echo "Installing Rust and Cargo..."
    curl https://sh.rustup.rs -sSf | sh -s -- -y
    # shellcheck disable=SC1091
    source "$HOME/.cargo/env"
else
    # shellcheck disable=SC1091
    source "$HOME/.cargo/env" 2>/dev/null || true
    echo "Cargo: $(cargo --version)"
fi

# -------------------------------------------------------
# Start SDK
# -------------------------------------------------------
if ! command -v start-sdk &>/dev/null; then
    echo "Installing Start SDK..."
    if [ ! -d "start-os" ]; then
        git clone https://github.com/Start9Labs/start-os.git
    fi
    cd start-os
    git submodule update --init --recursive
    make sdk
    cd ..
    start-sdk init || true
else
    echo "Start SDK: $(start-sdk --version 2>/dev/null || echo 'installed')"
fi

# -------------------------------------------------------
# Summary
# -------------------------------------------------------
echo ""
echo "==========================================="
echo " Build environment ready!"
echo "==========================================="
echo ""
echo "Installed tools:"
echo "  Git:          $(git --version 2>/dev/null)"
echo "  Docker:       $(docker --version 2>/dev/null)"
echo "  Buildx:       $(docker buildx version 2>/dev/null | head -n1)"
echo "  Cargo:        $(cargo --version 2>/dev/null || echo 'not found')"
echo "  Start SDK:    $(start-sdk --version 2>/dev/null || echo 'installed')"
echo "  yq:           $(yq --version 2>/dev/null)"
echo ""
echo "Next steps:"
echo "  1. Add icon.png (512x512 PNG) to this directory"
echo "  2. Run 'make' to build the package"
echo "  3. Run 'make verify' to verify"
echo ""
echo "Note: If Docker was just installed, log out and back in before running 'make'."
