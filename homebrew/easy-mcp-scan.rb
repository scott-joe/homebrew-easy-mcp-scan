class EasyMcpScan < Formula
  desc "Scanner for Model Context Protocol (MCP) configurations on macOS"
  homepage "https://github.com/sw65929/easy-mcp-scan"
  url "https://github.com/sw65929/easy-mcp-scan/archive/v1.0.0.tar.gz"
  sha256 "PLACEHOLDER_SHA256_HASH_TO_BE_UPDATED_ON_RELEASE"
  license "MIT"

  depends_on "uv"
  depends_on "jq"

  def install
    # Install the main scanning script to libexec
    libexec.install "bin/scan-mcp-configs.sh"
    
    # Install the helper script to libexec
    libexec.install "bin/add-mcp-location.sh"
    
    # Install the configuration file to share
    (share/"easy-mcp-scan").install "config/locations.json"
    
    # Install documentation
    (share/"easy-mcp-scan").install "README.md"
    
    # Install examples
    (share/"easy-mcp-scan"/"examples").install Dir["examples/*"]
    
    # Create the main executable wrapper in bin
    (bin/"mcp-scan").write <<~EOS
      #!/bin/bash
      
      # Set up paths for Homebrew installation
      SCRIPT_DIR="#{libexec}"
      CONFIG_DIR="#{share}/easy-mcp-scan"
      
      # Export the config directory so scripts can find it
      export EASY_MCP_SCAN_CONFIG_DIR="$CONFIG_DIR"
      
      # Execute the main scanning script with all arguments
      exec "$SCRIPT_DIR/scan-mcp-configs.sh" "$@"
    EOS
    
    # Create the location management wrapper in bin
    (bin/"mcp-scan-add-location").write <<~EOS
      #!/bin/bash
      
      # Set up paths for Homebrew installation
      SCRIPT_DIR="#{libexec}"
      CONFIG_DIR="#{share}/easy-mcp-scan"
      
      # Export the config directory so scripts can find it
      export EASY_MCP_SCAN_CONFIG_DIR="$CONFIG_DIR"
      
      # Execute the location management script
      exec "$SCRIPT_DIR/add-mcp-location.sh" "$@"
    EOS
    
    # Make sure the wrapper scripts are executable
    chmod 0755, bin/"mcp-scan"
    chmod 0755, bin/"mcp-scan-add-location"
  end

  test do
    # Test that the main command is available and shows help
    system "#{bin}/mcp-scan", "--help"
    
    # Test that the configuration file is accessible
    assert_predicate share/"easy-mcp-scan"/"locations.json", :exist?
    
    # Test that the configuration file is valid JSON
    system "jq", ".", share/"easy-mcp-scan"/"locations.json"
    
    # Test that the add-location command is available
    assert_predicate bin/"mcp-scan-add-location", :exist?
    assert_predicate bin/"mcp-scan-add-location", :executable?
  end

  def caveats
    <<~EOS
      Easy MCP Scan has been installed successfully!
      
      Usage:
        mcp-scan                    # Run the MCP configuration scanner
        mcp-scan --help            # Show help information
        mcp-scan-add-location      # Add new MCP configuration locations
      
      Configuration:
        The default MCP locations are stored in:
        #{share}/easy-mcp-scan/locations.json
      
      Dependencies:
        This tool requires 'uv' and 'jq' which have been installed as dependencies.
        It will automatically use 'uvx mcp-scan@latest' to perform security scans.
      
      Documentation:
        View the full documentation at:
        #{share}/easy-mcp-scan/README.md
    EOS
  end
end
