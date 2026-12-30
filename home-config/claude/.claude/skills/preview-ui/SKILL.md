---
name: preview-ui
description: Show a UI idea on screen so that the user can judge it by sight, before or during implementation. Use in any project whenever the user wants to see how something looks, or gives feedback that only a picture can settle - layout, spacing, color, icon choice, size. Triggers include "見た目で確認したい", "ブラウザで表示して", "こういうUIがいい", "イメージを見せて", "案を並べて", "show me a mockup", "preview this", and follow-up tweaks to a preview such as "gapをあけて" or "色を分けて". Not for writing a design guide (use design-md) and not for reviewing code.
---

# Preview UI

Words about looks are easy to misread. Put something on screen, check it yourself, then let the user react to it.

## 1. Pick the preview closest to the real thing

Read the project first, then take the first row that fits.

| Situation | Preview |
|---|---|
| A web app that already runs | Run it and apply a trial change. Use the `run` skill or the browser tools. |
| A single component in a project with Storybook | Add or edit a story. |
| UI that is already built in QML for the Omarchy shell | `omarchy agent look plugin <plugin dir>` |
| Nothing is built yet, or the real UI cannot render in a browser | A standalone HTML file (step 2) |

A trial change in a real app edits product code. Ask before the first edit, keep the change separate, and revert it when the user rejects it.

## 2. Build a standalone preview

Save it in the scratchpad directory, outside the repository.

Take the real values, so that the user judges the design and not your guess:

- Colors: the project's theme or tokens. On Omarchy, read `~/.local/state/omarchy/current/theme/colors.toml`.
- Sizes and rules: `DESIGN.md` when the project has one.
- Fonts: name the installed font in `font-family`.
- Icons: when using Nerd Fonts, render the candidates to an image with `magick label:` and look at them. A code point from memory can be the wrong glyph.

Show every state that changes the look side by side: normal, warning, empty, long text. Add a 2x copy for small elements. Say on the page that the values are samples.

## 3. Check it before the user sees it

Take a screenshot and `Read` it.

```bash
chromium --headless=new --user-data-dir=<scratchpad>/chromium-profile \
  --screenshot=<scratchpad>/preview.png --window-size=900,700 file://<scratchpad>/preview.html
```

Look for overlap, uneven gaps, clipped or off-center icons, and unreadable contrast. Nerd Font glyphs often overflow their character box, so give icons a fixed width.

## 4. Show it and iterate

Open it with `xdg-open <file>`. Then say what the page shows, which choices are yours, and where the preview can differ from the real rendering. An HTML copy of native UI never matches exactly.

For each piece of feedback, edit the same file, check it again, and reopen it.

When the user asks for alternatives, show two or three on one page with a label on each.

## 5. Publish only on request

Keep the preview local by default. Publish it as an artifact only when the user asks for one, wants to share it, or wants to see it on another device. Publishing uploads the content to claude.ai, and fonts installed on this machine can be missing elsewhere.

## 6. Carry the decisions forward

When a spec, issue or plan exists for this UI, write the decided values into it. After implementation, compare the real rendering with the preview.
