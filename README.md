# MCP Configuration Scanner

This directory contains scripts to scan for Model Context Protocol (MCP) configurations across all known locations on macOS.

## Files

- `scan-mcp-configs.sh` - Main comprehensive scanning script
- `mcp-scan` - Simple wrapper script for easier execution
- `locations.json` - Configuration file containing all known MCP locations
- `add-mcp-location.sh` - Helper script to add new locations to the config file
- `README.md` - This documentation file

## Installation

### Option 1: Homebrew Installation (Recommended)

```bash
# Coming soon - will be available via Homebrew tap
# brew tap your-username/easy-mcp-scan
# brew install easy-mcp-scan

# Then use from anywhere:
# mcp-scan
# mcp-scan-add-location
```

### Option 2: Direct Usage (Current)

```bash
# Clone or download the repository, then run:
./bin/mcp-scan

# Or run directly:
./bin/scan-mcp-configs.sh
```

## Usage

### Quick Start

```bash
# If installed via Homebrew:
mcp-scan

# If running locally:
./bin/mcp-scan

# Or run the full script directly
./bin/scan-mcp-configs.sh

# Show help
./bin/mcp-scan --help  # (or mcp-scan --help if installed via Homebrew)
```

### Sample Output

The scanner now automatically shows information about each MCP server before running security scans:

```
📦 MCP Server: context7
  • resolve-library-id: Resolves a package/product name to a Context7-compatible library ID and returns a list of matching libraries.
  • get-library-docs: Fetches up-to-date documentation for a library.

⚠️  Security scan will check these MCP server capabilities for potential risks
────────────────────────────────────────────────────────────────────────────────
Invariant MCP-scan v0.3.11

● Scanning /path/to/config.json found 1 server
│
└── context7
    ├── tool       resolve-library-id        ✅ 
    └── tool       get-library-docs          ✅ 
```

This gives you immediate context about what each MCP server does before showing the security analysis results.

### What the Script Does

1. **Loads Configuration**: Reads MCP locations from `locations.json`

2. **Shows Categories**: Displays all editor/application categories being scanned

3. **Checks for Configuration Files**: Scans all known MCP configuration locations including:
   - VSCode and VSCode Insiders
   - Cursor editor
   - Claude Desktop
   - Windsurf (Codeium)
   - Void Editor
   - Continue.dev
   - Zed editor
   - Supermaven
   - Aider
   - Replit Agent
   - Generic locations

4. **Inspects MCP Servers**: Automatically shows a concise summary of what each MCP server provides:
   - Tool names and brief descriptions
   - Server capabilities overview
   - **Security context** before running security scans

5. **Scans Found Configurations**: Uses `uvx mcp-scan@latest scan` to analyze each found file for security issues

6. **Provides Clean Summary**: Shows only found files and scan results (no noise from missing files)

7. **Searches for Additional Files**: Looks for other JSON files that might contain MCP configurations

### Sample Output

The script provides colored output showing:
- ✓ **Green**: Successfully found and scanned files
- ⚠ **Yellow**: Warnings (only for files that couldn't be scanned properly)
- ✗ **Red**: Errors or failed scans
- ℹ **Blue**: Information and instructions

The script now only shows files that were actually found, making the output much cleaner.

### Server Information Display

The scanner now automatically shows information about detected MCP servers before running security scans. This helps you:

- **Understand what MCP servers do** before the security analysis
- **Review server capabilities** and their potential security implications
- **Debug configuration issues** by seeing if servers are properly detected
- **Audit your MCP setup** to understand what access levels you've granted
- **Get context** for security scan results

**Security Note**: The server information display shows you exactly what capabilities each MCP server declares. This provides crucial context for understanding the security scan results that follow.

### Known MCP Configuration Locations

The script checks these locations automatically:

#### VSCode
- `~/Library/Application Support/Code/User/mcp.json`
- `~/.vscode/mcp.json`
- `~/Library/Application Support/Code/User/settings.json`

#### VSCode Insiders
- `~/Library/Application Support/Code - Insiders/User/mcp.json`
- `~/Library/Application Support/Code - Insiders/User/settings.json`

#### Cursor
- `~/.cursor/mcp.json`
- `~/Library/Application Support/Cursor/User/mcp.json`
- `~/Library/Application Support/Cursor/User/settings.json`

#### Claude Desktop
- `~/Library/Application Support/Claude/claude_desktop_config.json`

#### Other Editors
- `~/.codeium/windsurf/mcp_config.json` (Windsurf)
- `~/Library/Application Support/Windsurf/User/mcp.json` (Windsurf)
- `~/.void-editor/mcp.json` (Void Editor)
- `~/.continue/config.json` (Continue.dev)
- `~/Library/Application Support/continue/config.json` (Continue.dev)
- `~/.config/zed/settings.json` (Zed)
- `~/Library/Application Support/Zed/settings.json` (Zed)

#### Generic Locations
- `~/.config/mcp.json`
- `~/.mcp/config.json`
- `~/Library/Preferences/mcp.json`

## Requirements

- **uv/uvx**: The script requires `uvx` to run the MCP scanner
- **JSON Parser**: Either `jq` or `Node.js` (the script will handle this automatically)
- **macOS**: This script is designed specifically for macOS file system paths
- **Bash**: The script runs in bash shell

### Installing Requirements

```bash
# Install uv (which includes uvx) - Required
brew install uv

# JSON parsing - The script will offer to install jq automatically
# Or you can install manually:
brew install jq

# Alternative: Node.js (if jq is not available)
brew install node
```

### Automatic Dependency Management

The script now handles JSON parsing dependencies automatically:

1. **First choice**: Uses `jq` if available
2. **Auto-install**: If `jq` is missing but Homebrew is available, offers to install it
3. **Fallback**: Uses Node.js if `jq` is unavailable and user declines installation
4. **Graceful exit**: Provides clear instructions if neither is available

## Manual MCP Scanning Commands

The script also shows you how to run manual scans:

```bash
# Run complete scan with automatic server information display
./mcp-scan

# Scan all default locations
uvx mcp-scan@latest scan

# Scan with verbose output
uvx mcp-scan@latest scan --verbose

# Inspect servers only (no security scan)
uvx mcp-scan@latest inspect "/path/to/config.json"

# Scan a specific file
uvx mcp-scan@latest scan "/path/to/config.json"

# View whitelist
uvx mcp-scan@latest whitelist

# Get help
uvx mcp-scan@latest --help
./mcp-scan --help
```

## Troubleshooting

### "uvx is not installed"
Install uv: `brew install uv`

### "jq is not installed" (Auto-handled)
The script will automatically offer to install `jq` if you have Homebrew, or fall back to Node.js if available.

### "No MCP configuration files found"
This means you don't have any MCP servers configured yet. You might want to:
1. Set up MCP servers in your editors
2. Check if you're using different editors not covered by the script
3. Look for configuration files in non-standard locations

### "Could not parse file"
Some files (like general `settings.json` files) might exist but not contain MCP configurations. This is normal and expected.

## Adding New Locations

To add new MCP configuration locations, edit the `locations.json` file. You can either:

### Add to an existing category:
```json
{
  "locations": {
    "vscode": {
      "name": "Visual Studio Code",
      "paths": [
        "$HOME/Library/Application Support/Code/User/mcp.json",
        "$HOME/path/to/your/custom/config.json"
      ]
    }
  }
}
```

### Or create a new category:
```json
{
  "locations": {
    "my_editor": {
      "name": "My Custom Editor",
      "paths": [
        "$HOME/.myeditor/mcp.json"
      ]
    }
  }
}
```

Use `$HOME` in paths - the script will automatically expand them to your actual home directory.

### Using the Interactive Helper Script

For easier management, use the interactive `add-mcp-location.sh` helper script:

```bash
# Run the interactive helper
./add-mcp-location.sh
```

The interactive script will:

1. **Show current categories** with path counts
2. **Guide you through** creating new categories or adding to existing ones
3. **Validate inputs** (category names, file paths, extensions)
4. **Check for duplicates** and warn if a path already exists
5. **Create automatic backups** before making any changes
6. **Provide clear next steps** after successful updates

#### Example Interactive Flow:
```
=== MCP Location Manager ===
Add new MCP configuration locations to the scanner

ℹ Current categories in the configuration:
  • Visual Studio Code (vscode) - 3 path(s)
  • Cursor Editor (cursor) - 3 path(s)
  ...

❯ Enter category ID (lowercase, underscore for spaces):
  Examples: 'my_editor', 'custom_tool', 'vscode' (to add to existing)
> my_app

❯ Enter display name for this category:
  Examples: 'My Custom Editor', 'Development Tools'
> My Application

❯ Enter the full path to the MCP configuration file:
  Use $HOME for your home directory (recommended)
  Examples: '$HOME/.myeditor/mcp.json'
> $HOME/.myapp/mcp.json

=== Summary ===
Category: my_app
Display Name: My Application  
Path: $HOME/.myapp/mcp.json
```

## Project Structure

```
easy-mcp-scan/
├── bin/                    # Executable scripts
│   ├── mcp-scan           # Main wrapper script
│   ├── scan-mcp-configs.sh # Core scanning functionality
│   └── add-mcp-location.sh # Location management script
├── config/                 # Configuration files
│   └── locations.json     # Known MCP location definitions
├── docs/                   # Documentation
│   └── HOMEBREW_INSTALL.md # Homebrew installation guide
├── examples/               # Example MCP configurations
│   ├── claude-desktop-example.json
│   ├── vscode-example.json
│   └── docker-example.json
├── homebrew/               # Homebrew packaging
│   ├── easy-mcp-scan.rb   # Homebrew formula
│   └── update-formula.sh  # Formula update script
├── CHANGELOG.md           # Version history
├── LICENSE                # MIT license
└── README.md             # This file
```

## Examples

Check out the `examples/` directory for sample MCP configurations:
- **Claude Desktop**: Standard MCP server configurations
- **VSCode**: Development-focused MCP setups
- **Docker**: Container-based MCP servers

## About MCP (Model Context Protocol)

MCP is a protocol that allows AI applications to connect to external data sources and tools. This scanner helps you find and audit all MCP servers configured on your system for security and management purposes.
