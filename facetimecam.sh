#!/usr/bin/env bash
#
# install_facetimehd.sh
# ----------------------
# Installs the FaceTime HD webcam driver (facetimehd) via DKMS.
# Works on Ubuntu (any recent kernel) running on Apple hardware.
#
# Steps performed:
#   1. Install build dependencies
#   2. Clone the driver source (if not already present)
#   3. Clean any previous DKMS registration
#   4. Copy the source to /usr/src/<module>-<version>
#   5. Register the module with DKMS
#   6. Build & install the module for the running kernel
#   7. Load the driver
#   8. (Optional) Test with Cheese
#
# Run with: 
# chmod +x install_facetimehd.sh
# sudo ./install_facetimehd.sh
#

set -euo pipefail   # abort on errors, treat unset vars as errors

# -------------------------------------------------------------------------
# 1. Install required packages
# -------------------------------------------------------------------------
echo "=== Installing build dependencies ==="
apt-get update
apt-get install -y build-essential git dkms linux-headers-$(uname -r)

# -------------------------------------------------------------------------
# 2. Clone the driver repository (skip if you already have it)
# -------------------------------------------------------------------------
REPO_DIR="${HOME}/facetimehd"
if [[ ! -d "${REPO_DIR}" ]]; then
    echo "=== Cloning facetimehd repository ==="
    git clone https://github.com/patjak/facetimehd.git "${REPO_DIR}"
else
    echo "=== Repository already present at ${REPO_DIR} ==="
fi

cd "${REPO_DIR}"

# -------------------------------------------------------------------------
# 3. Determine the driver version from dkms.conf
# -------------------------------------------------------------------------
VERSION=$(grep '^PACKAGE_VERSION' dkms.conf | cut -d'"' -f2)
echo "Detected driver version: ${VERSION}"

# -------------------------------------------------------------------------
# 4. Remove any existing DKMS registration for this version
# -------------------------------------------------------------------------
echo "=== Removing any previous DKMS entry for facetimehd ${VERSION} ==="
dkms remove -m facetimehd -v "${VERSION}" --all || true   # ignore if none

# -------------------------------------------------------------------------
# 5. Copy source tree to /usr/src/facetimehd-<version>
# -------------------------------------------------------------------------
SRC_DIR="/usr/src/facetimehd-${VERSION}"
echo "=== Preparing source directory ${SRC_DIR} ==="
rm -rf "${SRC_DIR}"
mkdir -p "${SRC_DIR}"
cp -r ./* "${SRC_DIR}"

# -------------------------------------------------------------------------
# 6. Register the module with DKMS
# -------------------------------------------------------------------------
echo "=== Adding module to DKMS ==="
dkms add -m facetimehd -v "${VERSION}"

# -------------------------------------------------------------------------
# 7. Build and install for the current kernel
# -------------------------------------------------------------------------
echo "=== Building and installing the module ==="
dkms install -m facetimehd -v "${VERSION}"

# -------------------------------------------------------------------------
# 8. Load the module
# -------------------------------------------------------------------------
echo "=== Loading the facetimehd kernel module ==="
modprobe facetimehd

# -------------------------------------------------------------------------
# 9. Verify installation
# -------------------------------------------------------------------------
echo "=== Verifying module information ==="
modinfo facetimehd | head -n 10   # show a few key fields

# -------------------------------------------------------------------------
# 10. (Optional) Install and launch Cheese for a quick test
# -------------------------------------------------------------------------
if command -v cheese >/dev/null 2>&1; then
    echo "Cheese is already installed."
else
    echo "Installing Cheese (graphical webcam tester)..."
    apt-get install -y cheese
fi

echo "=== All done! ==="
echo "You can now run 'cheese' to view the webcam feed, or use"
echo "'v4l2-ctl --list-devices' to see the device node."
