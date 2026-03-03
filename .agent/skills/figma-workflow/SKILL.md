---
name: figma-workflow
description: Figma & Documentation Workflow
---

# Figma & Documentation Workflow

## 1. Project Initialization
Iteratively process Figma links to create `FigmaScreensReference.md`:
1. Use `get_screenshot` for visual analysis.
2. Record detailed description: UI elements, colors, sizes, states, navigation.
3. Move to the next screen only after the current one is documented.
4. **Critical:** Do not accumulate screenshots in context. Process one by one.

## 2. Development Process
- **Truth Source:** Always check `FigmaScreensReference.md` and `FigmaCode/` before implementation.
- **MCP Figma:** Use `get_code` (swift/swiftui) and `get_design_context` for gradients/tokens.
- **Verification:** Compare your implementation with Figma using `get_screenshot`.
- **NO GUESSING:** Every pixel, spacing, and color must match Figma exactly. Если данные отсутствуют, получите их через MCP, спросите у пользователя или проинформируйте его об этом.

## 3. UI/UX Standard Patterns
- **Loading/Splash:** If no splash in design, use app icon as background (blurred) + app icon foreground (centered) + `ProgressView`.
- **Empty States:** Hide edit/action buttons until content exists. Use `ContentUnavailableView`.
- **Small Screens:** No `.scaleToFill()` for onboarding images. Use `.scaledToFit()`.
- **Greetings:** Use `Date()` to vary greetings (Morning/Evening) or use neutral "Hello/Welcome".
- **Dynamic Updates:** Ensure state updates reactively without app restart.

## 4. Readiness Checklist
The project is **READY FOR ASSEMBLY** if:
- [ ] `FigmaScreensReference.md` is 100% complete.
- [ ] No SVG files remain.
- [ ] All User Flows are described.

---
**Assembly Command:**
When the project is ready, respond with:
"У тебя есть вся необходимая документация по экранам @FigmaScreensReference.md, МСП, ассеты уже загруженные и подписаны тут @ASSETS_LOADING_PLAN.md, а так же свифт код тут @FigmaCode/ тех экранов, которые в этой папке не хватает просто дублируют код соседних, просто разная информация там заполнена. Тебе нужно подтянуть информацию с фигма и заполнить точно так же. Так же у тебя есть болванка рабочего приложения на котором ты можешь собрать наше. Приступай к сборке."
