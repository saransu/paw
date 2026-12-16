# Interview checklist

What to ask when writing a story. The `paw-grill` skill defines how to ask: rounds, the decision log, and deferral. Offer concrete options drawn from the input and existing specs. Deferred items go under Open questions.

## Story

- Who is the actor? Is there more than one role with different permissions?
- What capability do they need, and what benefit does it give them?
- Is this one story or several? Split if it has more than one actor goal.

## Acceptance criteria

For the main path and for each item below that applies, ask for the exact precondition, action, and observable outcome:

- **Invalid input:** missing, malformed, or out-of-range values.
- **Permissions:** unauthenticated user, wrong role, another user's resource.
- **State conflicts:** resource already in the target state, concurrent edits, duplicates.
- **Limits:** maximum counts, sizes, rates, amounts.
- **Empty states:** no data, first use.
- **External failures:** a dependency is down or slow.
- **Side effects:** notifications, audit records, changes to other records.

## Context

- **Business rules:** calculations, limits, or policies that apply across ACs.
- **Out of scope:** what a reader might expect but this story does not cover.
- **Dependencies:** other stories, modules, or external systems.
- **NFRs:** which global or module NFRs apply; whether a new one is needed.
