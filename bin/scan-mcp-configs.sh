#!/bin/bash

# MCP Configuration Scanner for macOS
# This script finds and scans all known MCP configuration files using easy-mcp-scan

set -e

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "OPTIONS:"
    echo "  -h, --help    Show this help message"
    echo ""
    echo "This script scans for MCP configurations and shows server information before security scanning."
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Script directory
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

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to print colored output
print_header() {
    echo -e "${BLUE}=== $1 ===${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${CYAN}ℹ $1${NC}"
}

# Function to get concise MCP server summary using JSON parsing
get_mcp_summary() {
    local config_path="$1"
    
    # Run inspect command with JSON output
    local inspect_json
    if inspect_json=$(uvx mcp-scan@latest inspect --json "$config_path" 2>/dev/null); then
        if [[ -n "$inspect_json" ]]; then
            # Use jq to parse JSON and extract server information
            local summary
            if [[ "$USE_JQ" == "true" ]]; then
                # Create formatted summary with colors
                summary=$(echo "$inspect_json" | jq -r '
                    to_entries[] | .value as $config |
                    if ($config.servers | length > 0) then
                        ($config.servers[] | 
                            .name as $server_name |
                            $server_name + "\n" + 
                            (if .signature.tools | length > 0 then
                                ([.signature.tools[] | 
                                    .name as $tool_name |
                                    (.description // "No description available") as $desc |
                                    # Take first sentence or first 100 chars
                                    (if ($desc | test("\\.")) then
                                        ($desc | split(".")[0] + ".")
                                    else
                                        (if ($desc | length) > 100 then
                                            ($desc[0:100] + "...")
                                        else
                                            $desc
                                        end)
                                    end) as $short_desc |
                                    "TOOL_NAME:" + $tool_name + " DESC:" + $short_desc
                                ] | join("\n"))
                            else
                                "TOOL_NAME:none DESC:No tools available"
                            end)
                        )
                    else
                        empty
                    end' 2>/dev/null
                )
                
                # Format the output with colors and proper alignment
                if [[ -n "$summary" ]]; then
                    formatted_summary=""
                    while IFS= read -r line; do
                        if [[ "$line" =~ ^[A-Za-z0-9_-]+$ ]]; then
                            # Server name line
                            formatted_summary+="${BLUE}📦 MCP Server: ${CYAN}$line${NC}\n"
                        elif [[ "$line" =~ ^TOOL_NAME:(.*)\ DESC:(.*)$ ]]; then
                            tool_name="${BASH_REMATCH[1]}"
                            desc="${BASH_REMATCH[2]}"
                            # Format: "  • TOOL_NAME: Description"
                            formatted_summary+="  ${GREEN}• ${YELLOW}${tool_name}${NC}: ${desc}\n"
                        fi
                    done <<< "$summary"
                    summary="$formatted_summary"
                fi
            else
                # Fallback to Node.js if jq is not available
                raw_summary=$(echo "$inspect_json" | node -e '
                    const data = JSON.parse(require("fs").readFileSync(0, "utf8"));
                    for (const [path, config] of Object.entries(data)) {
                        if (config.servers && config.servers.length > 0) {
                            config.servers.forEach(server => {
                                console.log(server.name);
                                if (server.signature?.tools && server.signature.tools.length > 0) {
                                    server.signature.tools.forEach(tool => {
                                        let desc = tool.description || "No description available";
                                        // Take first sentence or first 100 chars
                                        let shortDesc;
                                        if (desc.includes(".")) {
                                            shortDesc = desc.split(".")[0] + ".";
                                        } else if (desc.length > 100) {
                                            shortDesc = desc.substring(0, 100) + "...";
                                        } else {
                                            shortDesc = desc;
                                        }
                                        console.log(`TOOL_NAME:${tool.name} DESC:${shortDesc}`);
                                    });
                                } else {
                                    console.log("TOOL_NAME:none DESC:No tools available");
                                }
                            });
                        }
                    }
                ' 2>/dev/null
                )
                
                # Format the Node.js output with colors
                if [[ -n "$raw_summary" ]]; then
                    formatted_summary=""
                    while IFS= read -r line; do
                        if [[ "$line" =~ ^[A-Za-z0-9_-]+$ ]]; then
                            # Server name line
                            formatted_summary+="${BLUE}📦 MCP Server: ${CYAN}$line${NC}\n"
                        elif [[ "$line" =~ ^TOOL_NAME:(.*)\ DESC:(.*)$ ]]; then
                            tool_name="${BASH_REMATCH[1]}"
                            desc="${BASH_REMATCH[2]}"
                            # Format: "  • TOOL_NAME: Description"
                            formatted_summary+="  ${GREEN}• ${YELLOW}${tool_name}${NC}: ${desc}\n"
                        fi
                    done <<< "$raw_summary"
                    summary="$formatted_summary"
                fi
            fi
            
            if [[ -n "$summary" ]]; then
                echo -e "$summary"
                return 0
            fi
        fi
    fi
    
    return 1
}

# Function to check and install jq if needed
check_and_install_jq() {
    if command -v jq &> /dev/null; then
        return 0  # jq is already installed
    fi
    
    print_warning "jq is required to parse the configuration file"
    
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
    echo "  • Alternative: Use Node.js fallback (see below)"
    echo
    return 1
}

# Function to parse JSON using Node.js as fallback
parse_json_with_node() {
    local json_file="$1"
    local query="$2"
    
    node -e "
        const fs = require('fs');
        const data = JSON.parse(fs.readFileSync('$json_file', 'utf8'));
        const query = '$query';
        
        if (query === 'categories') {
            console.log(Object.keys(data.locations).join('\\n'));
        } else if (query.startsWith('name:')) {
            const category = query.split(':')[1];
            console.log(data.locations[category]?.name || '');
        } else if (query.startsWith('paths:')) {
            const category = query.split(':')[1];
            const paths = data.locations[category]?.paths || [];
            console.log(paths.join('\\n'));
        }
    "
}

# Check if required tools are available
if ! command -v uvx &> /dev/null; then
    print_error "uvx is not installed. Please install uv first: brew install uv"
    exit 1
fi

# Check for jq or Node.js
USE_JQ=true
USE_NODE=false

if ! check_and_install_jq; then
    # Try Node.js as fallback
    if command -v node &> /dev/null; then
        print_info "Using Node.js as JSON parser fallback"
        USE_JQ=false
        USE_NODE=true
    else
        print_error "Neither jq nor Node.js is available"
        echo
        print_info "Please install one of the following:"
        echo "  • jq: brew install jq"
        echo "  • Node.js: brew install node"
        exit 1
    fi
fi

if [ ! -f "$CONFIG_FILE" ]; then
    print_error "Configuration file not found: $CONFIG_FILE"
    exit 1
fi

print_header "MCP Configuration Scanner for macOS"
echo "Scanning for MCP configurations in known locations..."
echo

# Get paths from the configuration file
print_info "Loading configuration from: $CONFIG_FILE"
echo

# Arrays to track results
declare -a config_paths=()
declare -a found_configs=()
declare -a successful_scans=()
declare -a failed_scans=()
declare -a categories=()

# Extract all paths from the JSON config file
if [ "$USE_JQ" = true ]; then
    # Use jq for JSON parsing
    while IFS= read -r category; do
        categories+=("$category")
        category_name=$(jq -r ".locations.\"$category\".name" "$CONFIG_FILE")
        
        while IFS= read -r path; do
            # Replace $HOME with actual home directory
            expanded_path="${path/\$HOME/$HOME}"
            config_paths+=("$expanded_path")
        done < <(jq -r ".locations.\"$category\".paths[]" "$CONFIG_FILE")
        
    done < <(jq -r '.locations | keys[]' "$CONFIG_FILE")
else
    # Use Node.js fallback for JSON parsing
    while IFS= read -r category; do
        categories+=("$category")
        category_name=$(parse_json_with_node "$CONFIG_FILE" "name:$category")
        
        while IFS= read -r path; do
            # Replace $HOME with actual home directory
            expanded_path="${path/\$HOME/$HOME}"
            config_paths+=("$expanded_path")
        done < <(parse_json_with_node "$CONFIG_FILE" "paths:$category")
        
    done < <(parse_json_with_node "$CONFIG_FILE" "categories")
fi

# Display categories being scanned
print_header "Categories being scanned"
for category in "${categories[@]}"; do
    if [ "$USE_JQ" = true ]; then
        category_name=$(jq -r ".locations.\"$category\".name" "$CONFIG_FILE")
    else
        category_name=$(parse_json_with_node "$CONFIG_FILE" "name:$category")
    fi
    print_info "• $category_name"
done
echo

# Check which config files exist
print_header "Checking for configuration files"
total_paths=${#config_paths[@]}
found_count=0

for config_path in "${config_paths[@]}"; do
    if [[ -f "$config_path" ]]; then
        print_success "Found: $config_path"
        found_configs+=("$config_path")
        ((found_count++))
    fi
done

echo
print_info "Found $found_count configuration file(s) out of $total_paths checked"

if [[ ${#found_configs[@]} -eq 0 ]]; then
    print_error "No MCP configuration files found!"
    echo
    print_info "You might want to:"
    echo "  1. Check if you have any MCP servers configured in your editors"
    echo "  2. Look for additional configuration locations specific to your setup"
    echo "  3. Create MCP configurations if you haven't already"
    exit 0
fi

echo
print_header "Scanning found configuration files with mcp-scan"

# Scan each found configuration file
for config_path in "${found_configs[@]}"; do
    echo
    print_info "Scanning: $config_path"
    
    # Show concise MCP server summary before security scan
    get_mcp_summary "$config_path" && print_info "Scan will check these MCP server capabilities for potential risks"
    
    echo "$(printf '─%.0s' {1..80})"
    
    if uvx mcp-scan@latest scan "$config_path" 2>/dev/null; then
        successful_scans+=("$config_path")
    else
        print_error "Failed to scan or no MCP servers found in: $config_path"
        failed_scans+=("$config_path")
    fi
done

# Summary
echo
print_header "Scan Summary"
print_info "Configuration files found: ${#found_configs[@]} / $total_paths"
print_success "Successful scans: ${#successful_scans[@]}"

if [[ ${#failed_scans[@]} -gt 0 ]]; then
    print_error "Failed scans: ${#failed_scans[@]}"
fi

if [[ ${#successful_scans[@]} -gt 0 ]]; then
    echo
    print_success "Successfully scanned files:"
    for file in "${successful_scans[@]}"; do
        echo "  ✓ $file"
    done
fi

if [[ ${#failed_scans[@]} -gt 0 ]]; then
    echo
    print_warning "Files that couldn't be scanned (may not contain MCP configs):"
    for file in "${failed_scans[@]}"; do
        echo "  ⚠ $file"
    done
fi



echo
print_success "Scan complete!"
