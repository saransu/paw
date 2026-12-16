---
name: paw-grill
description: >-
  Interview the user relentlessly until every conflict, ambiguity, and
  decision branch is resolved or explicitly deferred. Never guesses, never
  assumes, never answers its own questions. Use whenever a task needs
  decisions or facts only the user has: unclear requests, choosing between
  options, writing specs, breaking work into contracts. Other paw skills load
  it for every user interview. Triggers: "grill me", "interview me", "ask me
  everything", "don't assume anything".
---

# paw-grill

Resolve every open item with the user before the caller acts on it.

## Hard rules

1. **Never guess or assume.** Never fill a gap with a default, a convention, or what seems likely.
2. **Never answer your own question.** If evidence suggests an answer, offer it as the recommended option and still ask.
3. **Ask only what the user must decide or alone knows.** Verify everything else from code, files, and specs first. Ask about a fact only when sources are missing or contradict each other.
4. **Stop only when every item is resolved or deferred.** An item is deferred only when the user defers it by its ID.
5. **In a subagent, do not interview.** You cannot reach the user. Return every open item to the caller as a question, with its ID and why it matters.

## 1. Build the item list

From the caller's scope, list every:

- **Unknown:** a fact or value no source provides.
- **Ambiguity:** a statement with more than one reasonable reading.
- **Conflict:** sources that disagree with each other or with the user's earlier answers.
- **Decision branch:** a choice whose answer changes what happens next.

Give each item an ID (`D1`, `D2`, …), the question, and what it blocks. Order conflicts first, then items other items depend on.

## 2. Ask a round

Ask with `AskUserQuestion`, at most 4 questions per call.

- One decision per question.
- Options are concrete and mutually exclusive. Each option's description states its consequence.
- Put a recommended option first, marked `(Recommended)`, only when evidence supports it; cite the evidence in its description.
- Prefix each question with its item ID.

## 3. Process the answers

An answer resolves its item only when it is concrete and unambiguous. Otherwise the item stays open:

- **Vague** ("fast", "normal", "the usual"): ask for a concrete value.
- **Two possible readings:** restate both and ask which.
- **"You decide":** propose a recommendation with its reason and ask the user to confirm it. Only the confirmation resolves the item.

After each round:

- Check every answer against earlier answers and sources. A contradiction becomes a new conflict item, asked next round.
- Add the new items each answer opens.

## 4. Show the decision log

After each round, show:

| ID | Item | Status | Decision |
|---|---|---|---|
| D1 | {question} | resolved / open / deferred | {answer, or what is missing} |

The user may change any earlier decision. Reopen every item that depended on it.

Repeat rounds until no item is open.

## 5. Hand back

1. Show the final log and ask the user to confirm it as a whole.
2. Return to the caller: each resolved decision with source `User, {YYYY-MM-DD}`, and each deferred item with its question. The caller decides where deferred items are recorded.
