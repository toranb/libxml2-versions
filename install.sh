#!/bin/bash

# Build libxml2 2.13.6 from source with simple aliases
set -e

# Configuration
LIBXML2_VERSION="2.13.6"
DOWNLOAD_URL="https://download.gnome.org/sources/libxml2/2.13/libxml2-2.13.6.tar.xz"
INSTALL_PREFIX="$HOME/libxml2-local"
BUILD_DIR="libxml2-build"

echo "Building libxml2 ${LIBXML2_VERSION} locally..."

# Clean up any previous build
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# Download source
echo "Downloading libxml2 source..."
curl -L -o "libxml2-${LIBXML2_VERSION}.tar.xz" "$DOWNLOAD_URL"

# Extract
echo "Extracting source..."
tar -xf "libxml2-${LIBXML2_VERSION}.tar.xz"
cd "libxml2-${LIBXML2_VERSION}"

# Configure
echo "Configuring build..."
./configure \
    --prefix="$INSTALL_PREFIX" \
    --enable-shared \
    --enable-static \
    --with-history \
    --with-icu \
    --without-python \
    --without-lzma

# Build
echo "Building libxml2..."
make -j$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)

# Install
echo "Installing to $INSTALL_PREFIX..."
make install

# Create .local/bin directory if it doesn't exist
mkdir -p "$HOME/.local/bin"

# Create simple wrapper scripts that mimic the Homebrew commands
echo "Creating wrapper scripts in ~/.local/bin..."

cat > "$HOME/.local/bin/xml2-config" << 'EOF'
#!/bin/bash
export PKG_CONFIG_PATH="$HOME/libxml2-local/lib/pkgconfig:$PKG_CONFIG_PATH"
export LD_LIBRARY_PATH="$HOME/libxml2-local/lib:$LD_LIBRARY_PATH"
exec "$HOME/libxml2-local/bin/xml2-config" "$@"
EOF

cat > "$HOME/.local/bin/xmllint" << 'EOF'
#!/bin/bash
export LD_LIBRARY_PATH="$HOME/libxml2-local/lib:$LD_LIBRARY_PATH"
exec "$HOME/libxml2-local/bin/xmllint" "$@"
EOF

cat > "$HOME/.local/bin/xmlcatalog" << 'EOF'
#!/bin/bash
export LD_LIBRARY_PATH="$HOME/libxml2-local/lib:$LD_LIBRARY_PATH"
exec "$HOME/libxml2-local/bin/xmlcatalog" "$@"
EOF

# Make them executable
chmod +x "$HOME/.local/bin/xml2-config"
chmod +x "$HOME/.local/bin/xmllint" 
chmod +x "$HOME/.local/bin/xmlcatalog"

echo ""
echo "✅ libxml2 ${LIBXML2_VERSION} built and installed successfully!"
echo ""
echo "Installation directory: $INSTALL_PREFIX"
echo ""
echo "Add this to your ~/.bashrc or ~/.zshrc:"
echo "export PATH=\"\$HOME/.local/bin:\$PATH\""
echo "export PKG_CONFIG_PATH=\"\$HOME/libxml2-local/lib/pkgconfig:\$PKG_CONFIG_PATH\""
echo ""
echo "Then reload your shell with: source ~/.bashrc (or ~/.zshrc)"
echo ""
echo "After that, these commands will use your libxml2 2.13.6:"
echo "  xml2-config --version"
echo "  xmllint --version"
echo "  pkg-config --modversion libxml-2.0"
echo ""
echo "For compiling programs:"
echo "  gcc \$(xml2-config --cflags --libs) your_program.c"
echo "  # or"
echo "  gcc \$(pkg-config --cflags --libs libxml-2.0) your_program.c"
echo ""

# Clean up build directory
cd ../..
rm -rf "$BUILD_DIR"

echo "Build directory cleaned up. Installation complete!"
