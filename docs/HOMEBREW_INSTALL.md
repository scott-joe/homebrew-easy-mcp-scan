# Homebrew Installation Guide

This document explains how to install and distribute `easy-mcp-scan` via Homebrew.

## Quick Install (Once Published)

```bash
# If we create a custom tap
brew tap your-username/easy-mcp-scan
brew install easy-mcp-scan

# Or if submitted to homebrew-core (after acceptance)
brew install easy-mcp-scan
```

## Development and Testing

### Testing the Formula Locally

1. **Set up a local tap for testing**:
   ```bash
   # Create a local tap directory
   mkdir -p /opt/homebrew/Library/Taps/local/homebrew-test
   
   # Copy the formula to the local tap
   cp easy-mcp-scan.rb /opt/homebrew/Library/Taps/local/homebrew-test/Formula/
   ```

2. **Install from local tap**:
   ```bash
   # Install from the local tap
   brew install local/test/easy-mcp-scan
   
   # Or test without installing
   brew test local/test/easy-mcp-scan
   ```

3. **Test the installation**:
   ```bash
   # Test the main command
   mcp-scan --help
   
   # Test the add-location command
   mcp-scan-add-location
   
   # Run a full scan (if you have MCP configs)
   mcp-scan
   ```

### Publishing Your Own Tap

1. **Create a GitHub repository** for your tap (e.g., `homebrew-easy-mcp-scan`):
   ```bash
   mkdir homebrew-easy-mcp-scan
   cd homebrew-easy-mcp-scan
   mkdir Formula
   cp /path/to/easy-mcp-scan.rb Formula/
   git init
   git add .
   git commit -m "Add easy-mcp-scan formula"
   git remote add origin https://github.com/your-username/homebrew-easy-mcp-scan.git
   git push -u origin main
   ```

2. **Users can then install via**:
   ```bash
   brew tap your-username/easy-mcp-scan
   brew install easy-mcp-scan
   ```

## Formula Requirements

Before the formula can work, you need:

### 1. GitHub Release
Create a tagged release on GitHub:
```bash
git tag -a v1.0.0 -m "Version 1.0.0"
git push origin v1.0.0
```

### 2. Update SHA256 Hash
After creating a release, update the formula:
```bash
# Download the release tarball
curl -L https://github.com/your-username/easy-mcp-scan/archive/v1.0.0.tar.gz -o easy-mcp-scan-1.0.0.tar.gz

# Calculate SHA256
shasum -a 256 easy-mcp-scan-1.0.0.tar.gz

# Update the sha256 line in easy-mcp-scan.rb with the calculated hash
```

### 3. Update URLs
In `easy-mcp-scan.rb`, update:
- `homepage` to your actual GitHub repository URL
- `url` to your actual release tarball URL
- `sha256` to the calculated hash

## Installation Structure

When installed via Homebrew, the files are organized as:

```
/opt/homebrew/
├── bin/
│   ├── mcp-scan                    # Main executable wrapper
│   └── mcp-scan-add-location      # Location management wrapper
├── libexec/
│   ├── scan-mcp-configs.sh        # Core scanning script
│   └── add-mcp-location.sh        # Location management script
└── share/easy-mcp-scan/
    ├── locations.json              # MCP location configuration
    └── README.md                   # Documentation
```

## Usage After Installation

Once installed via Homebrew:

```bash
# Run MCP configuration scan
mcp-scan

# Show help
mcp-scan --help

# Add new MCP configuration locations
mcp-scan-add-location

# View configuration
less /opt/homebrew/share/easy-mcp-scan/locations.json
```

## Uninstallation

```bash
brew uninstall easy-mcp-scan

# If you created a custom tap, you can also remove it
brew untap your-username/easy-mcp-scan
```

## Submitting to homebrew-core

For wider distribution, you can submit to homebrew-core, but note the strict requirements:

1. **Notable software**: Must be well-known or widely useful
2. **Stable**: Must have stable releases
3. **Maintained**: Active development
4. **Open source**: Must be open source
5. **No duplicates**: Must not duplicate existing formulae

See: https://docs.brew.sh/Acceptable-Formulae

## Troubleshooting

### "Formula not found"
- Ensure you've tapped the correct repository
- Check the formula name matches exactly

### "Dependencies not satisfied"
- Ensure `uv` and `jq` are available: `brew install uv jq`

### "Command not found after install"
- Try running `brew link easy-mcp-scan`
- Check if `/opt/homebrew/bin` is in your PATH

### "Configuration file not found"
- The configuration should be at `/opt/homebrew/share/easy-mcp-scan/locations.json`
- If missing, try reinstalling: `brew reinstall easy-mcp-scan`

## Development Notes

### Path Management
The scripts use environment variables to find configuration files:
- `EASY_MCP_SCAN_CONFIG_DIR` - Set by wrapper scripts to point to config directory
- Falls back to relative paths for local development

### Testing Changes
To test formula changes:
```bash
# Edit the formula
vim easy-mcp-scan.rb

# Test the formula
brew test easy-mcp-scan

# Reinstall to test changes
brew uninstall easy-mcp-scan
brew install --build-from-source easy-mcp-scan
```
