# claude-code-starter config (bash). Required field: VAULT_PATH.
# Copy to config.sh and edit, then run: ./setup.sh -c config.sh

# Required: Obsidian Vault のフルパス（unix形式パス）。
# 例: /c/Users/<your-name>/Documents/Obsidian
VAULT_PATH='/c/Users/YOUR_NAME/Documents/Obsidian'

# Optional: Python 実行コマンド。'uv run python' か 'python'。
PYTHON_RUNNER='uv run python'

# Optional: 主言語。`ja` または `en`。
LANGUAGE='ja'
LANGUAGE_LABEL='日本語'

# Optional: settings.json の defaultMode。bypassPermissions は配布版で非推奨。
DEFAULT_MODE='acceptEdits'

# Optional: 音声入力 (Claude Code voice mode)。true/false 文字列。
ENABLE_VOICE='false'

# Optional: 利用する Claude モデルID。Claude Code の既定に任せるなら空文字でも可。
CLAUDE_MODEL='claude-opus-4-7'
