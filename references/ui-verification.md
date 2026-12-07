# UI design and verification

Scope: read-only checks and reporting. This reference does not change the host environment, install tools, or start services; any edit it leads to still follows the project root, no-global-write, and rollback rules in the skill.

Use it when building a page, an app screen, or an interaction component, and when a change touches layout or visual style.

1. **Fix the direction first.** Before writing code, state in no more than five lines: the user, the core action, the visual tone, and one design decision that shows what the product is. Check existing brand assets, components, and design variables first; add shared colors, type, and spacing only where they are missing. Small revisions extend the current visual system, and redesigns keep content and behavior as agreed.
2. **List the states that apply.** Cover keyboard focus, hover, disabled, loading, empty, error, and long content for each component's purpose. Verify the core flow can be completed by keyboard, and check contrast, field labels, touch target size, image alternative text, and reduced-motion support where relevant.
3. **Verify with screenshots.** For responsive web pages, capture at roughly 1440px and 390px unless the project defines breakpoints. Check information hierarchy, text truncation, primary actions, and unexpected horizontal scrolling against the stated direction. After a fix, recapture under the same conditions. Report the page URL, viewport sizes, screenshot paths, and remaining issues. For native or single-size interfaces, verify against the target device specification.
## Colour constraints

- Do not use blue-to-purple gradients. This covers page backgrounds, buttons, card washes, text fills, glows, and decoration, and it includes indigo-to-violet and cyan-to-magenta blends.
- Build hierarchy with one accent colour plus neutral steps. Vary lightness or surface elevation instead of ramping hue from blue into purple.
- Dark themes use a low-saturation accent or plain neutral surfaces. Do not brighten a dark interface with violet glow.
- If a design genuinely needs purple, or a blend that reads as blue-purple, ask the user before implementing it.
- When the project already defines design variables, reuse them. Do not introduce a second accent colour.
