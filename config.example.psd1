@{
    # Required: Obsidian Vault のフルパス。setup が無ければ作成する。
    # 例: 'C:\Users\<your-name>\Documents\Obsidian'
    VAULT_PATH        = 'C:\Users\YOUR_NAME\Documents\Obsidian'

    # Optional: Python 実行コマンド。`uv run python` または `python`。
    PYTHON_RUNNER     = 'uv run python'

    # Optional: 主言語。`ja` または `en`。CLAUDE.md とskillの応答言語に影響。
    LANGUAGE          = 'ja'

    # Optional: ラベル表示。setup が自動でこのキーの値も書き換える。
    LANGUAGE_LABEL    = '日本語'

    # Optional: settings.json の defaultMode。bypassPermissions は配布版で非推奨。
    DEFAULT_MODE      = 'acceptEdits'

    # Optional: 音声入力 (Claude Code voice mode)。boolean文字列。
    ENABLE_VOICE      = 'false'

    # Optional: 利用する Claude モデルID。Claude Code の既定に任せるなら空。
    CLAUDE_MODEL      = 'claude-opus-4-7'
}
