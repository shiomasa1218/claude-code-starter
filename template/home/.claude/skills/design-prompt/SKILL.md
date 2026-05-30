---
name: design-prompt
description: UIデザインツール（Figma、FigmaMake等）向けのプロンプトに、デザイン参考サイトの指示を自動付加する。Use when the user says "デザイン", "UI", "Figma", "FigmaMake", "画面作って", "design prompt", or wants to generate a UI/design prompt.
argument-hint: [デザインの要件や画面の説明]
---

# Design Prompt Enhancer

ユーザーが入力したUI/デザイン要件に、デザイン参考サイトのガイドラインを付加してFigma/FigmaMake向けプロンプトを生成する。

## Workflow

1. ユーザーの入力（`$1`）をデザイン要件として受け取る
2. 以下のデザイン参考を組み込んだプロンプトを生成する
3. そのまま貼り付け可能な形式で出力する

## デザイン参考サイト

| カテゴリ | URL | 用途 |
|---------|-----|------|
| デザインプリンシプル | https://developer.apple.com/design/human-interface-guidelines | Apple HIG準拠のUI設計基準 |
| 動的アニメーション | https://www.diane-betrue.com | マイクロインタラクション・トランジションの参考 |
| スクロール体験 | http://thinqlo.co.jp | スクロール連動アニメーション・画面遷移の参考 |
| シンプルUI | https://firefly.adobe.com | ミニマルで直感的なインターフェースの参考 |

## 出力フォーマット

以下の構成でプロンプトを生成する：

```
## Design Requirements
（ユーザーの要件をそのまま記載）

## Design Principles
- Follow Apple Human Interface Guidelines (https://developer.apple.com/design/human-interface-guidelines)
- Prioritize clarity, deference, and depth
- Use consistent spacing, typography hierarchy, and color system

## Visual & Interaction Style
- Smooth, dynamic animations inspired by https://www.diane-betrue.com
- Scroll-driven transitions and parallax effects referencing http://thinqlo.co.jp
- Clean, minimal interface layout inspired by https://firefly.adobe.com

## Additional Guidelines
- Responsive design (desktop-first, mobile-adaptive)
- Accessible contrast ratios (WCAG AA)
- Use system fonts or modern sans-serif (SF Pro, Inter)
- Subtle micro-interactions on hover/click
```

## Rules

- ユーザーの要件が英語なら英語、日本語なら日本語でDesign Requirementsを記載
- Design Principles以降は常に英語（Figma/FigmaMake向け）
- 要件が曖昧な場合もそのまま出力し、ユーザーに確認は求めない
