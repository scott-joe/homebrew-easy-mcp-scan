#!/bin/bash

# Script to update the Homebrew formula with a new version and SHA256 hash
# Usage: ./update-formula.sh <version> <github-username>

set -e

VERSION="$1"
GITHUB_USER="${2:-sw65929}"  # Default to sw65929, but allow override

if [[ -z "$VERSION" ]]; then
    echo "Usage: $0 <version> [github-username]"
    echo "Example: $0 v1.0.0 sw65929"
    exit 1
fi

# Remove 'v' prefix if present for consistency
VERSION_NO_V="${VERSION#v}"
VERSION_WITH_V="v${VERSION_NO_V}"

FORMULA_FILE="easy-mcp-scan.rb"
TEMP_DIR=$(mktemp -d)
TARBALL_NAME="easy-mcp-scan-${VERSION_WITH_V}.tar.gz"
TARBALL_PATH="$TEMP_DIR/$TARBALL_NAME"

echo "🔄 Updating Homebrew formula for version ${VERSION_WITH_V}..."

# Download the release tarball
TARBALL_URL="https://github.com/${GITHUB_USER}/easy-mcp-scan/archive/${VERSION_WITH_V}.tar.gz"
echo "📥 Downloading tarball from: $TARBALL_URL"

if ! curl -L "$TARBALL_URL" -o "$TARBALL_PATH"; then
    echo "❌ Failed to download tarball. Make sure the release ${VERSION_WITH_V} exists on GitHub."
    echo "   Create the release first with: git tag -a ${VERSION_WITH_V} -m 'Version ${VERSION_NO_V}' && git push origin ${VERSION_WITH_V}"
    rm -rf "$TEMP_DIR"
    exit 1
fi

# Calculate SHA256
echo "🔐 Calculating SHA256 hash..."
if command -v shasum >/dev/null; then
    SHA256=$(shasum -a 256 "$TARBALL_PATH" | cut -d' ' -f1)
elif command -v sha256sum >/dev/null; then
    SHA256=$(sha256sum "$TARBALL_PATH" | cut -d' ' -f1)
else
    echo "❌ Neither shasum nor sha256sum found. Cannot calculate SHA256."
    rm -rf "$TEMP_DIR"
    exit 1
fi

echo "✅ SHA256: $SHA256"

# Update the formula file
echo "📝 Updating formula file..."

# Create a backup
cp "$FORMULA_FILE" "${FORMULA_FILE}.backup"

# Update the URL and SHA256 in the formula
sed -i.tmp \
    -e "s|url \"https://github\.com/.*/archive/.*\.tar\.gz\"|url \"$TARBALL_URL\"|" \
    -e "s|sha256 \".*\"|sha256 \"$SHA256\"|" \
    "$FORMULA_FILE"

# Remove the temporary file created by sed -i
rm -f "${FORMULA_FILE}.tmp"

# Clean up
rm -rf "$TEMP_DIR"

echo "✅ Formula updated successfully!"
echo ""
echo "📋 Changes made:"
echo "   • Version: ${VERSION_WITH_V}"
echo "   • URL: $TARBALL_URL"  
echo "   • SHA256: $SHA256"
echo ""
echo "🔍 Review the changes:"
echo "   diff ${FORMULA_FILE}.backup $FORMULA_FILE"
echo ""
echo "📤 Next steps:"
echo "   1. Test the formula: brew test easy-mcp-scan"
echo "   2. Commit the changes: git add $FORMULA_FILE && git commit -m 'Update formula to ${VERSION_WITH_V}'"
echo "   3. Create/update your Homebrew tap with the new formula"

# Show the diff
echo ""
echo "📝 Diff of changes:"
if command -v diff >/dev/null; then
    diff "${FORMULA_FILE}.backup" "$FORMULA_FILE" || true
fi
