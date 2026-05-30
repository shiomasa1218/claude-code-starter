---
name: translate
description: Translates text between English and Japanese automatically. Use when the user pastes or types text and wants a translation, says "translate", "翻訳", "英訳", "和訳", or when text is clearly in one language and the user wants the other.
---

# Auto Translate (EN ↔ JP)

Detect the input language and translate to the other:
- **English input** → Japanese output
- **Japanese input** → English output
- **Mixed** → Translate each part to the other language

## Rules

1. **Detect language automatically** — no need for the user to specify direction
2. **Natural translation** — not literal/robotic. Match the tone and register of the original
3. **Technical terms** — keep technical terms accurate. Include the original term in parentheses when helpful (e.g., 「依存性注入（Dependency Injection）」)
4. **Code blocks** — do NOT translate code. Only translate comments and surrounding prose
5. **Output format** — just the translation. No preamble like "Here's the translation:"
6. If the user provides additional context or instructions (e.g., "カジュアルに", "formal tone"), respect that
