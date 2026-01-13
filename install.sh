#!/bin/bash
# Celestia Engineering Plugin Installer for Claude Code
# Usage: curl -sSL https://raw.githubusercontent.com/celestiaorg/celestia-engineering/main/install.sh | bash

set -e

PLUGIN_VERSION="2.0.0"
MARKETPLACE_NAME="celestia-marketplace"
PLUGIN_NAME="celestia-engineering"
GITHUB_REPO="celestiaorg/celestia-engineering"

echo "Installing celestia-engineering plugin for Claude Code..."

# Create directories
echo "Creating marketplace directories..."
mkdir -p ~/.claude/plugins/marketplaces/$MARKETPLACE_NAME/plugins
mkdir -p ~/.claude/plugins/marketplaces/$MARKETPLACE_NAME/.claude-plugin
mkdir -p ~/.claude/plugins/cache/$MARKETPLACE_NAME/$PLUGIN_NAME/$PLUGIN_VERSION

# Clone the plugin
echo "Cloning plugin repository..."
if [ -d ~/.claude/plugins/marketplaces/$MARKETPLACE_NAME/plugins/$PLUGIN_NAME ]; then
  echo "Plugin directory exists, pulling latest..."
  git -C ~/.claude/plugins/marketplaces/$MARKETPLACE_NAME/plugins/$PLUGIN_NAME pull
else
  git clone https://github.com/$GITHUB_REPO.git \
    ~/.claude/plugins/marketplaces/$MARKETPLACE_NAME/plugins/$PLUGIN_NAME
fi

# Create marketplace.json
echo "Creating marketplace configuration..."
cat > ~/.claude/plugins/marketplaces/$MARKETPLACE_NAME/.claude-plugin/marketplace.json << EOF
{
  "name": "$MARKETPLACE_NAME",
  "owner": {
    "name": "Celestia",
    "url": "https://github.com/celestiaorg"
  },
  "metadata": {
    "description": "Celestia development plugins for Claude Code",
    "version": "1.0.0"
  },
  "plugins": [
    {
      "name": "$PLUGIN_NAME",
      "description": "Celestia/Cosmos SDK development workflows. 12 agents, 8 commands, 2 skills.",
      "version": "$PLUGIN_VERSION",
      "author": { "name": "Celestia Team" },
      "homepage": "https://github.com/$GITHUB_REPO",
      "tags": ["celestia", "cosmos-sdk", "blockchain", "go", "ibc", "hyperlane"],
      "source": "./plugins/$PLUGIN_NAME"
    }
  ]
}
EOF

# Copy to cache
echo "Setting up plugin cache..."
cp -r ~/.claude/plugins/marketplaces/$MARKETPLACE_NAME/plugins/$PLUGIN_NAME/* \
  ~/.claude/plugins/cache/$MARKETPLACE_NAME/$PLUGIN_NAME/$PLUGIN_VERSION/
cp -r ~/.claude/plugins/marketplaces/$MARKETPLACE_NAME/plugins/$PLUGIN_NAME/.claude-plugin \
  ~/.claude/plugins/cache/$MARKETPLACE_NAME/$PLUGIN_NAME/$PLUGIN_VERSION/

# Update known_marketplaces.json
MARKETPLACES_FILE=~/.claude/plugins/known_marketplaces.json
if [ -f "$MARKETPLACES_FILE" ]; then
  if ! grep -q "$MARKETPLACE_NAME" "$MARKETPLACES_FILE"; then
    echo "Adding marketplace to known_marketplaces.json..."
    # Remove trailing } and add new entry
    sed -i.bak 's/}$/,/' "$MARKETPLACES_FILE"
    cat >> "$MARKETPLACES_FILE" << EOF
  "$MARKETPLACE_NAME": {
    "source": {
      "source": "github",
      "repo": "$GITHUB_REPO"
    },
    "installLocation": "$HOME/.claude/plugins/marketplaces/$MARKETPLACE_NAME",
    "lastUpdated": "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)"
  }
}
EOF
  fi
else
  echo "Creating known_marketplaces.json..."
  cat > "$MARKETPLACES_FILE" << EOF
{
  "$MARKETPLACE_NAME": {
    "source": {
      "source": "github",
      "repo": "$GITHUB_REPO"
    },
    "installLocation": "$HOME/.claude/plugins/marketplaces/$MARKETPLACE_NAME",
    "lastUpdated": "$(date -u +%Y-%m-%dT%H:%M:%S.000Z)"
  }
}
EOF
fi

# Update installed_plugins.json
INSTALLED_FILE=~/.claude/plugins/installed_plugins.json
if [ -f "$INSTALLED_FILE" ]; then
  if ! grep -q "$PLUGIN_NAME@$MARKETPLACE_NAME" "$INSTALLED_FILE"; then
    echo "Adding plugin to installed_plugins.json..."
    # This is a simple append - in practice you'd want proper JSON manipulation
    python3 << EOF
import json
with open('$INSTALLED_FILE', 'r') as f:
    data = json.load(f)
data['plugins']['$PLUGIN_NAME@$MARKETPLACE_NAME'] = [{
    'scope': 'user',
    'installPath': '$HOME/.claude/plugins/cache/$MARKETPLACE_NAME/$PLUGIN_NAME/$PLUGIN_VERSION',
    'version': '$PLUGIN_VERSION',
    'installedAt': '$(date -u +%Y-%m-%dT%H:%M:%S.000Z)',
    'lastUpdated': '$(date -u +%Y-%m-%dT%H:%M:%S.000Z)'
}]
with open('$INSTALLED_FILE', 'w') as f:
    json.dump(data, f, indent=2)
EOF
  fi
fi

# Update settings.json
SETTINGS_FILE=~/.claude/settings.json
if [ -f "$SETTINGS_FILE" ]; then
  if ! grep -q "$PLUGIN_NAME@$MARKETPLACE_NAME" "$SETTINGS_FILE"; then
    echo "Enabling plugin in settings.json..."
    python3 << EOF
import json
with open('$SETTINGS_FILE', 'r') as f:
    data = json.load(f)
if 'enabledPlugins' not in data:
    data['enabledPlugins'] = {}
data['enabledPlugins']['$PLUGIN_NAME@$MARKETPLACE_NAME'] = True
with open('$SETTINGS_FILE', 'w') as f:
    json.dump(data, f, indent=2)
EOF
  fi
fi

echo ""
echo "✅ Installation complete!"
echo ""
echo "Next steps:"
echo "1. Restart Claude Code (exit and run 'claude' again)"
echo "2. Run '/plugin' to verify the plugin is listed"
echo "3. Try '/celestia-engineering:workflows:review --help'"
echo ""
