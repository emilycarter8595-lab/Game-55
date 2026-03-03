---
name: ai-rules
description: AI Guardrails & Code Style
---

# AI Guardrails & Code Style

## 1. General Restrictions
- Do not change public interfaces without a migration plan.
- No new dependencies without approval.
- Any new files must follow FSD folder structure.
- **No legacy:** Do not suggest pre-iOS 16 solutions.

## 2. Senior Code Style
- **Human-like:** Code must look like it was written by a human, not an LLM. 
- **Concise:** No redundant comments, no explaining the obvious.
- **Clean:** If code is removed, delete it completely. No "commented out" code or traces of refactoring.
- **No Emojis:** Prohibited in code/logs unless part of the app's UI.
- **Privacy:** Always exclude `**/xcuserdata` and `**/xcshareddata` from commits.

## 3. Navigation & State
- **Feature Isolation:** Feature routes should be reported outwards, not pushed internally.
- **Safety:** Always use `@MainActor` for UI updates.
- **Errors:** Graceful error handling via VM/UI, no "raw" errors in logs.

## 4. Design System Integration
- Use components from `Shared/UI`. 
- **Zero Hardcode:** No hardcoded colors/spacings/fonts in features. Use tokens.
- **Validation:** Always verify Figma conformity via `get_screenshot`.
