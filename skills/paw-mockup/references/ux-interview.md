# UX interview

What to ask before building any option. The `paw-grill` skill defines how to ask. Offer concrete options drawn from the stories, existing screens, and the codebase; ask only what those sources do not answer.

## Users and context

- **Who** uses the screen? One role or several with different needs?
- **Expertise:** first-time, occasional, or daily power users?
- **Frequency:** how often a user opens it, and how long they stay.
- **Device and environment:** desktop, mobile, tablet, kiosk; office, field, counter; mouse, touch, keyboard-only, barcode scanner.

## Task

- **Primary task:** the one thing most users come to do. What does success look like?
- **Secondary tasks**, in order of importance.
- **Entry and exit:** where users come from, and where they go next.
- **Interruptions:** can the task be left half-done? Must progress be kept (draft, autosave)?

## Data and input size

- **Volume:** typical and maximum count of each list (rows, cards, items, options). Decides table vs cards, pagination vs scroll, search and filters.
- **Content length:** typical and maximum length of each text value (names, descriptions, addresses). Decides wrapping, truncation, and column widths.
- **Value ranges:** typical and maximum numbers and amounts, including currency and decimals. Decides field widths and alignment.
- **Input effort:** how many fields per entry; single entry or bulk entry; typed, selected, or scanned.

## Priorities

- **At a glance:** what must be visible without scrolling or clicking.
- **Primary action:** the single most important action on the screen.
- **Comparison:** must users compare items side by side?
- **Scanning vs reading:** do users scan many items quickly, or read one in depth?

## Feedback and safety

- **Destructive actions:** which need confirmation, and which can be undone instead?
- **Validation timing:** while typing, on leaving a field, or on submit?
- **Wait:** which actions take noticeable time, and what the user sees meanwhile.

## Constraints

- **Existing patterns:** screens this one must look and behave consistently with.
- **Accessibility needs** beyond the `paw-design` rules (e.g. screen-reader-heavy users, large-text users).
