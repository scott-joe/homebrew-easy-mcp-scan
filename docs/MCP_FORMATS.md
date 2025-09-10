# MCP Server Format Support

## What formats does `mcp-scan@latest` support?

Based on our analysis and the comprehensive location database, `mcp-scan@latest` supports **any MCP server that follows the Model Context Protocol standard**, regardless of how it's launched. This includes:

## ✅ **Supported Launch Methods**

### 1. **uvx-based servers** (Python/PyPI packages)
```json
{
  "server-name": {
    "command": "uvx",
    "args": ["mcp-server-filesystem", "/path/to/files"]
  }
}
```

### 2. **npx-based servers** (Node.js/npm packages)
```json
{
  "server-name": {
    "command": "npx", 
    "args": ["-y", "@modelcontextprotocol/server-brave-search"],
    "env": {
      "API_KEY": "your-key"
    }
  }
}
```

### 3. **Docker containers**
```json
{
  "server-name": {
    "command": "docker",
    "args": [
      "run", "--rm", "-i",
      "--network", "host",
      "mcp-server-postgres:latest"
    ]
  }
}
```

### 4. **Direct executables**
```json
{
  "server-name": {
    "command": "node",
    "args": ["/path/to/custom-server.js"]
  }
}
```

### 5. **SSE (Server-Sent Events) endpoints**
```json
{
  "server-name": {
    "url": "https://mcp.example.com/sse"
  }
}
```

## 🔍 **How mcp-scan works**

The `mcp-scan@latest` tool operates by:

1. **Reading MCP configuration files** (JSON format)
2. **Starting MCP servers** according to their configuration
3. **Querying the MCP protocol** to discover tools, prompts, and resources
4. **Analyzing capabilities** for security and functionality
5. **Reporting findings** in human-readable or JSON format

## 📋 **Key Capabilities**

- **Protocol-agnostic**: Works with any valid MCP server implementation
- **Multi-platform**: Supports different operating systems and environments  
- **Environment variables**: Handles authentication tokens and configuration
- **Working directories**: Supports relative path resolution
- **Network servers**: Can connect to remote MCP endpoints
- **Security scanning**: Analyzes MCP servers for potential risks
- **Inspection mode**: Shows server capabilities without security verification

## 🏗️ **Architecture Requirements**

For a server to work with `mcp-scan`, it must:
- ✅ Implement the [Model Context Protocol](https://modelcontextprotocol.io/) specification
- ✅ Support stdin/stdout communication OR Server-Sent Events
- ✅ Respond to MCP handshake and capability discovery
- ✅ Provide tool/prompt/resource metadata

The launch method (uvx, npx, Docker, etc.) is irrelevant as long as the server speaks MCP protocol correctly.

## 📍 **Detected Applications**

Our comprehensive database includes 20+ MCP-enabled applications:
- **Code Editors**: VSCode, Cursor, Zed, Windsurf
- **AI Assistants**: Claude Desktop, GitHub Copilot, Sourcegraph Cody
- **IDEs**: JetBrains suite (IntelliJ, PyCharm, WebStorm, Rider)
- **Terminals**: Warp Terminal, Tabby Terminal
- **Extensions**: Cline, Roo-Cline
- **Development Tools**: Aider, Continue.dev, Supermaven
- **Utilities**: MCP Inspector, MCP Config Manager

## 🔧 **Testing Your MCP Server**

To test if your MCP server works with mcp-scan:

```bash
# Test server directly
uvx mcp-scan@latest inspect /path/to/your/config.json

# Run security scan
uvx mcp-scan@latest scan /path/to/your/config.json

# Get JSON output for automation
uvx mcp-scan@latest scan --json /path/to/your/config.json
```
