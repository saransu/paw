# Visual rules

Every rule applies through theme tokens: use the token that satisfies the rule, never a raw value.

## Spacing

- Every spacing value (padding, margin, gap, offsets) is a multiple of 4px.
- **Proximity groups related data.** Space inside a group is smaller than space between groups. Data that belongs together (a label and its value, a field and its error, a card's title and metadata) is visibly grouped; unrelated groups are visibly separated.
- Use at most three spacing steps per level of grouping, applied consistently across the page.

## Typography

- At most 4 font sizes per page.
- Larger font size → smaller line-height ratio. Body text ~1.5; headings ~1.1–1.3.
- Hierarchy comes from size and weight together; at most 3 font weights per page.
- Body text line length is 45–75 characters.
- Do not use color alone to show hierarchy.

## Color

- **60/30/10:** about 60% dominant (neutral background), 30% secondary (surfaces, secondary elements), 10% accent (primary actions, highlights).
- **Elevation:** an elevated surface (card, popover, modal, menu) has a lighter background than the surface beneath it, in light and dark themes alike.
- **Semantic colors carry meaning only.** Success, warning, error, and info colors mark status; never use them decoratively.
- **Contrast (WCAG AA):** text at least 4.5:1 against its background; large text (≥ 24px, or ≥ 18.66px bold) and UI components such as borders, icons, and focus rings at least 3:1.
- Never convey information by color alone; pair it with text, an icon, or shape. Exception: where space is too limited for a text or icon pair (e.g. a dense table cell or a small status dot), color alone is acceptable if the meaning is available on hover, focus, or in a nearby legend.

## Interaction

- Every interactive element has visible hover, focus, active, and disabled states from the theme.
- Focus is always visible when navigating by keyboard.
- Touch targets are at least 44×44px when the app supports touch devices.

## Data states

Every view that displays data has a designed loading, empty, and error state.

- **Loading:** reserves the layout of the loaded content (skeleton or placeholder) so the page does not jump.
- **Empty:** says what is missing and offers the next action, if one exists.
- **Error:** says what failed and how to recover (retry, go back, contact).

## Responsive

- Apply only when the project explicitly supports the screen size (stated in its CLAUDE.md or specs). If unknown, ask.
- Use the theme's breakpoints. Layout changes at breakpoints; tokens for spacing and type may step down, never to raw values.
