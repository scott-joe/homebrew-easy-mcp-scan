# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Homebrew formula for easy installation
- Organized project structure with proper directories
- Example MCP configurations for different editors
- Support for uvx, npx, and Docker-based MCP servers
- **Comprehensive MCP location database**: Added support for 20+ MCP-enabled applications:
  - **JetBrains IDEs**: IntelliJ IDEA, PyCharm, WebStorm, Rider, Android Studio
  - **VSCode Extensions**: Cline, Roo-Cline
  - **Additional AI Tools**: GitHub Copilot, Sourcegraph Cody, BoltAI, Tabby Terminal
  - **MCP Utilities**: MCP Inspector, MCP Config Manager, MCP-Cloud
  - **Platform Support**: Windows and Linux paths for cross-platform compatibility
  - **Warp Terminal**: Full integration with Warp's MCP configuration system
- Platform-specific path support with `platforms` field
- Notes field for applications with non-file-based configurations
- Version 2.0 configuration format with enhanced metadata

### Changed
- Reorganized codebase into logical directories (bin/, config/, docs/, etc.)
- Updated scripts to work with both local and Homebrew installations
- **Major configuration upgrade**: locations.json now covers comprehensive MCP ecosystem
- Enhanced location detection with cross-platform support

## [1.0.0] - 2024-09-10

### Added
- Initial release of MCP configuration scanner
- Support for scanning MCP configs across multiple editors and applications
- Interactive location management via `add-mcp-location.sh`
- Automatic server information display before security scanning
- JSON configuration for known MCP locations
- Support for jq and Node.js fallback for JSON parsing
- Comprehensive README with usage instructions

### Features
- Scans VSCode, Cursor, Claude Desktop, and other MCP-enabled applications
- Displays MCP server capabilities before security analysis
- Colored output for better user experience
- Backup functionality for configuration changes
- Extensible location configuration system
