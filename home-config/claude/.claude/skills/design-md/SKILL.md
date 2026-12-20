---
name: design-md
description: Use to create or update a DESIGN.md in the current directory, in Google Stitch format (a brand and design system written as YAML tokens plus Markdown prose). Combines analysis of the existing codebase, research on a reference UI or service (URL or name), and an interview to extract design tokens. Use for "design.mdを作りたい", "〇〇みたいなUI/デザインにしたい" and "デザインシステムを文書化したい".
argument-hint: [reference UI, service name or URL (optional)]
---

DESIGN.md is a self-contained format that tells AI agents about a brand and design system. It has two parts: YAML frontmatter (machine-readable tokens) and Markdown prose (human-readable explanation).

The full spec is in `references/spec.md`. It holds the token schema, the definitions and order of the eight sections, and examples. **Read `references/spec.md` once before you start generating.**

Work through the four phases in order.

## Phase 1: Gather

Collect clues for the design tokens from everything available below.

1. **Analyze the existing codebase.** If a project exists under the current directory, search CSS variables (`:root { --* }`), the Tailwind config (the theme in `tailwind.config.*`), design token files (`tokens.json` and similar) and the main component implementations (button, input, card). Extract the colors, fonts, corner radii and spacing values actually used.
2. **Research the reference UI or service.** Ask the user whether there is a UI or service to reference.
   - If a URL is given: use WebFetch to analyze the page's HTML/CSS and its visual traits (colors, fonts, layout, radii, spacing, component feel).
   - If only a name is given: use WebSearch to find the official site or a brand guideline article, then analyze the URL you found with WebFetch.
   - If WebFetch is unavailable or analysis is hard, estimate the tokens from search result text and blog articles.
3. **Interview.** Use AskUserQuestion for qualitative information the above cannot fill: brand personality, target users, the feeling the UI should give, and which reference traits matter most. Ask one question at a time, with a recommendation.

If sources conflict (the codebase values disagree with the mood of the reference UI the user named), ask the user which wins.

## Phase 2: Draft

Summarize what you gathered in tables, by `colors` / `typography` / `rounded` / `spacing` / `components`, and show them to the user. Write the full YAML in the next phase. A value with a short purpose note is enough here (for example `primary: #1A1C1E`, a deep ink color for headings and body).

Apply the user's corrections and repeat until approved. Then go to the next phase.

## Phase 3: Generate

Follow `references/spec.md` exactly and generate:

- **YAML frontmatter:** `version: alpha`, `name`, `description`, `colors` (`primary` is required), `typography`, `rounded`, `spacing` and `components`, from the approved draft. Token names are English (`primary`, `body-md`). Use token references such as `{colors.primary}` where possible to avoid duplication.
- **Markdown body:** the eight sections (Overview / Colors / Typography / Layout / Elevation & Depth / Shapes / Components / Do's and Don'ts) as `##` headings in the specified order. Write the prose in Japanese. Token names stay English. You may omit a section with no relevant information.
  - **Components:** prefer the components you actually detected in Phase 1. If detection was thin, fill in with a common set (button, input, card, chip, modal) and make that clear.
  - **Do's and Don'ts:** compute the contrast ratio for the main color pairs you set (body text color on background color, for example) and check them against WCAG AA (4.5:1 for normal text, 3:1 for large text). Write any pair that fails as a "Don't" item and propose an alternative.

## Phase 4: Save

Check whether `DESIGN.md` already exists directly under the current working directory.

- **If it exists:** show the diff between the existing content and the new content, and write only after the user confirms the overwrite.
- **If it does not exist:** create it.

After saving, report the path of the generated `DESIGN.md` and a summary of the main tokens.
