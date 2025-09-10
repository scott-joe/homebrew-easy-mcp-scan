#!/bin/bash

# Interactive helper script to add new MCP configuration locations
# Usage: ./add-mcp-location.sh

set -e

# Ensure we have the right PATH for commands
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Configuration file with MCP locations
# Support both local development and Homebrew installation
if [[ -n "$EASY_MCP_SCAN_CONFIG_DIR" ]]; then
    # Homebrew installation - use the config directory set by wrapper
    CONFIG_FILE="$EASY_MCP_SCAN_CONFIG_DIR/locations.json"
else
    # Local development - use relative path from bin/ to config/
    CONFIG_FILE="$SCRIPT_DIR/../config/locations.json"
fi

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_info() {
    echo -e "${CYAN}ℹ $1${NC}"
}

print_prompt() {
    echo -e "${CYAN}❯ $1${NC}"
}

print_header() {
    echo -e "${BLUE}=== $1 ===${NC}"
}

# Function to check and install jq if needed
check_and_install_jq() {
    if command -v jq &> /dev/null; then
        return 0  # jq is already installed
    fi
    
    print_warning "jq is required to modify the configuration file"
    
    # Check if brew is available
    if command -v brew &> /dev/null; then
        echo
        read -p "Would you like to install jq using Homebrew? (y/N): " -r
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            print_info "Installing jq via Homebrew..."
            if brew install jq; then
                print_success "Successfully installed jq"
                return 0
            else
                print_error "Failed to install jq via Homebrew"
                return 1
            fi
        fi
    fi
    
    print_error "jq is required but not installed"
    echo
    print_info "Please install jq using one of these methods:"
    echo "  • macOS: brew install jq"
    echo "  • Ubuntu/Debian: sudo apt-get install jq"
    echo "  • CentOS/RHEL: sudo yum install jq"
    exit 1
}

# Check if jq is available
if ! check_and_install_jq; then
    exit 1
fi

if [ ! -f "$CONFIG_FILE" ]; then
    print_error "Configuration file not found: $CONFIG_FILE"
    exit 1
fi

# Interactive CLI interface
print_header "MCP Location Manager"
echo "Add new MCP configuration locations to the scanner"
echo

# Show current categories
print_info "Current categories in the configuration:"
jq -r '.locations | keys[]' "$CONFIG_FILE" | while read -r cat; do
    cat_name=$(jq -r ".locations.\"$cat\".name" "$CONFIG_FILE")
    path_count=$(jq -r ".locations.\"$cat\".paths | length" "$CONFIG_FILE")
    echo "  • $cat_name ($cat) - $path_count path(s)"
done
echo

# Get category input
while true; do
    print_prompt "Enter category ID (lowercase, underscore for spaces):"
    echo "  Examples: 'my_editor', 'custom_tool', 'vscode' (to add to existing)"
    read -r CATEGORY
    
    if [[ -z "$CATEGORY" ]]; then
        print_error "Category cannot be empty"
        continue
    fi
    
    if [[ ! "$CATEGORY" =~ ^[a-z][a-z0-9_]*$ ]]; then
        print_error "Category must start with a letter and contain only lowercase letters, numbers, and underscores"
        continue
    fi
    
    break
done

# Check if category exists
CATEGORY_EXISTS=false
if jq -e ".locations.\"$CATEGORY\"" "$CONFIG_FILE" > /dev/null 2>&1; then
    CATEGORY_EXISTS=true
    existing_name=$(jq -r ".locations.\"$CATEGORY\".name" "$CONFIG_FILE")
    print_info "Category '$CATEGORY' already exists as: $existing_name"
    NAME="$existing_name"
else
    # Get display name for new category
    while true; do
        print_prompt "Enter display name for this category:"
        echo "  Examples: 'My Custom Editor', 'Development Tools'"
        read -r NAME
        
        if [[ -z "$NAME" ]]; then
            print_error "Display name cannot be empty"
            continue
        fi
        
        break
    done
fi

# Get file path
while true; do
    print_prompt "Enter the full path to the MCP configuration file:"
    echo "  Use \$HOME for your home directory (recommended)"
    echo "  Examples: '\$HOME/.myeditor/mcp.json', '\$HOME/Library/Application Support/MyApp/config.json'"
    read -r PATH
    
    if [[ -z "$PATH" ]]; then
        print_error "Path cannot be empty"
        continue
    fi
    
    # Basic validation - should be a reasonable path
    if [[ ! "$PATH" =~ \.(json|yaml|yml|toml|conf)$ ]]; then
        print_warning "Path doesn't end with a common config file extension (.json, .yaml, .yml, .toml, .conf)"
        read -p "Continue anyway? (y/N): " -r
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            continue
        fi
    fi
    
    break
done

echo
print_header "Summary"
echo "Category: $CATEGORY"
echo "Display Name: $NAME"
echo "Path: $PATH"
if [ "$CATEGORY_EXISTS" = true ]; then
    print_info "This will add the path to the existing '$CATEGORY' category"
else
    print_info "This will create a new category called '$CATEGORY'"
fi
echo

read -p "Proceed with these settings? (y/N): " -r
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_info "Operation cancelled"
    exit 0
fi

echo

# Create backup
print_info "Creating backup of configuration file..."
if ! cp "$CONFIG_FILE" "$CONFIG_FILE.backup"; then
    print_error "Failed to create backup file"
    exit 1
fi
print_success "Backup created: $CONFIG_FILE.backup"
echo

# Check for duplicate paths
if jq -r '.locations[].paths[]' "$CONFIG_FILE" 2>/dev/null | grep -Fxq "$PATH" 2>/dev/null; then
    print_warning "This path already exists in the configuration!"
    existing_category=$(jq -r --arg path "$PATH" '.locations | to_entries[] | select(.value.paths[] == $path) | .key' "$CONFIG_FILE" 2>/dev/null)
    existing_name=$(jq -r ".locations.\"$existing_category\".name" "$CONFIG_FILE" 2>/dev/null)
    print_info "Found in category: $existing_name ($existing_category)"
    echo
    read -p "Add it anyway? (y/N): " -r
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Operation cancelled - no changes made"
        rm "$CONFIG_FILE.backup"
        exit 0
    fi
fi

# Perform the update
print_info "Updating configuration file..."

if [ "$CATEGORY_EXISTS" = true ]; then
    print_info "Adding path to existing category: $CATEGORY"
    
    # Add path to existing category
    if ! jq ".locations.\"$CATEGORY\".paths += [\"$PATH\"]" "$CONFIG_FILE" > "$CONFIG_FILE.tmp"; then
        print_error "Failed to update configuration file"
        rm -f "$CONFIG_FILE.tmp"
        exit 1
    fi
    
    mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
    print_success "✅ Added path '$PATH' to category '$CATEGORY'"
else
    print_info "Creating new category: $CATEGORY"
    
    # Create new category
    if ! jq ".locations.\"$CATEGORY\" = {\"name\": \"$NAME\", \"paths\": [\"$PATH\"]}" "$CONFIG_FILE" > "$CONFIG_FILE.tmp"; then
        print_error "Failed to update configuration file"
        rm -f "$CONFIG_FILE.tmp"
        exit 1
    fi
    
    mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
    print_success "✅ Created new category '$CATEGORY' with path '$PATH'"
fi

echo
print_header "Success!"
print_success "Configuration file updated successfully"
print_info "Backup available at: $CONFIG_FILE.backup"
echo
print_info "Next steps:"
echo "  • Run './easy-mcp-scan' to test the new configuration"
echo "  • The scanner will now check your new location: $PATH"
echo
print_info "To undo changes: mv $CONFIG_FILE.backup $CONFIG_FILE"
