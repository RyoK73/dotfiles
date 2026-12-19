# DESIGN.md official spec reference

Source: https://github.com/google-labs-code/design.md `docs/spec.md` (Apache-2.0, Google Labs, version: alpha)

DESIGN.md has two parts: YAML frontmatter (machine-readable tokens) and Markdown body (human-readable explanation and rationale). The tokens are the source of truth. The body explains the context in which they apply.

## 1. YAML frontmatter schema

```yaml
version: <string>          # optional, currently "alpha"
name: <string>              # required
description: <string>       # optional
colors:
  <token-name>: <Color>
typography:
  <token-name>: <Typography>
rounded:
  <scale-level>: <Dimension>
spacing:
  <scale-level>: <Dimension | number>
components:
  <component-name>:
    <token-name>: <string|token reference>
```

- `<scale-level>` is any string key, such as `xs`/`sm`/`md`/`lg`/`xl`/`full`.
- **Color**: a valid CSS color string. Hex (`#RGB`/`#RRGGBB`/`#RRGGBBAA`), named colors, `rgb()`/`hsl()`/`hwb()`, `oklch()`/`oklab()`/`lch()`/`lab()`, `color-mix()`. It is converted to sRGB internally for the WCAG contrast check. **Hex is the recommended default.**
- **Typography**: `fontFamily`(string) / `fontSize`(Dimension) / `fontWeight`(number, e.g. 400, 700) / `lineHeight`(Dimension | unitless number; unitless is a multiplier of fontSize and is the recommended CSS practice) / `letterSpacing`(Dimension) / `fontFeature`(string, font-feature-settings) / `fontVariation`(string, font-variation-settings).
- **Dimension**: a string with a unit. The only valid units are `px` / `em` / `rem`.
- **Token Reference**: `{path.to.token}` refers to another value in the YAML tree. It normally points to a primitive value (`colors.primary-60`, for example; a group itself is not allowed). Inside `components`, a reference to a composite value (`{typography.label-md}`) is also allowed.

### colors
`map<string, Color>`. **`primary` is required at minimum.** When there are several palettes, the usual naming order is `primary`/`secondary`/`tertiary`/`neutral`.

### typography
`map<string, Typography>`. Many design systems have 9 to 15 typography levels. The usual naming is a semantic category (`headline`/`display`/`body`/`label`/`caption`) times a size (`small`/`medium`/`large`).

### rounded
`map<string, Dimension>`. Corner radius tokens for buttons, cards and similar.

### spacing
`map<string, Dimension | number>`. A spacing scale identifier mapped to a dimension, or to a unitless number such as a column count.

### components
`map<string, map<string, string>>`. A component identifier mapped to its sub-tokens. A value is a literal or a reference to another token.

**Component property tokens**: `backgroundColor`(Color) / `textColor`(Color) / `typography`(Typography) / `rounded`(Dimension) / `padding`(Dimension) / `size`(Dimension) / `height`(Dimension) / `width`(Dimension)

**Variants**: define state variants (active/hover/pressed and so on) as separate keys. Example: `button-primary`, `button-primary-hover`, `button-primary-active`.

```yaml
components:
  button-primary:
    backgroundColor: "{colors.primary-60}"
    textColor: "{colors.primary-20}"
    rounded: "{rounded.md}"
    padding: 12px
  button-primary-hover:
    backgroundColor: "{colors.primary-70}"
```

## 2. Markdown body sections

Only `##` (h2) headings are parsed as sections. You may use `#` (h1) for the document title, but it is not treated as a section. **Sections are optional, but the ones that exist must appear in the order below.**

| # | Section name | Alias |
|---|---|---|
| 1 | Overview | Brand & Style |
| 2 | Colors | — |
| 3 | Typography | — |
| 4 | Layout | Layout & Spacing |
| 5 | Elevation & Depth | Elevation |
| 6 | Shapes | — |
| 7 | Components | — |
| 8 | Do's and Don'ts | — |

### Overview (Brand & Style)
A general description of the look and feel of the product. Describe the brand personality, the target users, and the emotion the UI should evoke (playful or professional, dense or sparse, and so on). It acts as the high-level criterion for an agent's judgment where no individual token is defined.

### Colors
A description of the main color palette. It includes at least `primary`. If there are several palettes, describe each role (for example primary = headings and body, secondary = borders and annotations, tertiary = interaction only, neutral = background).

### Typography
The font strategy. Describe the font families used, and the role, weight and use of each level (heading, body, label, and so on).

### Layout (Layout & Spacing)
The grid model (Fluid, Fixed-Max-Width, and so on) and the spacing scale (base unit, padding inside containers, and so on).

### Elevation & Depth (Elevation)
How visual hierarchy is built. Describe whether it uses shadows, or alternatives such as tonal layers, borders and contrast.

### Shapes
The policy for corner radius and corner treatment (minimum radius, consistency rules).

### Components
Style guidance for common components: buttons, chips, lists, tooltips, checkboxes, radio buttons, input fields and so on, including each state (hover/active/error and so on). Adding domain-specific components is also encouraged.

### Do's and Don'ts
Practical guidelines and pitfalls. Example:
```markdown
## Do's and Don'ts

- Do use the primary color only for the single most important action per screen
- Don't mix rounded and sharp corners in the same view
- Do maintain WCAG AA contrast ratios (4.5:1 for normal text)
- Don't use more than two font weights on a single screen
```

## 3. Recommended token names (non-normative)

- **Colors**: `primary`, `secondary`, `tertiary`, `neutral`, `surface`, `on-surface`, `error`
- **Typography**: `headline-display`, `headline-lg`, `headline-md`, `body-lg`, `body-md`, `body-sm`, `label-lg`, `label-md`, `label-sm`
- **Rounded**: `none`, `sm`, `md`, `lg`, `xl`, `full`

## 4. Handling unknown content

| Case | Behavior |
|---|---|
| Unknown section heading | Keep it as is. Not an error (for example `## Iconography`) |
| Unknown color token name | Accept if the value is valid |
| Unknown typography token name | Accept |
| Unknown spacing value | Accept. If it is not a valid Dimension, keep it as a string |
| Unknown component property | Accept with a warning |
| Duplicate section heading | Error. Reject the file (for example two `## Colors`) |
