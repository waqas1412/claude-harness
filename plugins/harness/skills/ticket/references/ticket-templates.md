# Ticket template

Read this when actually drafting a ticket. Token values (`TICKET_PREFIX`, `TRACKER`,
`TRACKER_BROWSE_URL`) come from `.claude/harness/profile.md`. No em dashes.

Write for a product manager, a QA tester and a developer who were not in the conversation. After one
read, each must know what the ticket is about, what to expect when it is done, and how to test it.
Use simple, clear English: short sentences, everyday words, full sentences. No identifiers, file paths,
function names, formulas, library names, or migration numbers. Name screens and buttons by their label
on screen. Keep every number, name and behaviour exact.

## One skeleton, four fillings
Every type shares the same three-part skeleton. Only the middle section's name and the pair at the end
change, so a reader who has seen one ticket can read any of them.

1. **The core issue in two lines.** What is wrong or missing, and who it happens to. No preamble, no
   restating the title.
2. **A numbered middle**, five steps as the target. Its name depends on the type.
3. **A pair of results**, both as plain text under bold lead-ins, so the gap between the two is the whole
   point of the ticket.

A task also ends with **How to test**, because its middle lists what changes, not how to check it. For a
bug and a story the middle already is the test, so write it so QA can follow it as written.

| Type | Middle section | Pair at the end |
|---|---|---|
| Bug | Steps to reproduce | Actual result / Expected result |
| Story, feature | Steps the person takes | Today / After this ships |
| Task, refactor | What changes | Today / After this ships, then How to test |
| Spike, investigation | What to investigate | Open question / What a good answer settles |

Five is a target, not a quota: four or six is fine when the work needs it, but a bug needing ten steps
is usually two bugs, and a task with ten changes is usually two tasks.

## Bug
```markdown
TYPE: Bug · PARENT: <TICKET-KEY> (if any)
TITLE: <Area>: <the wanted behaviour in one short line>

<Two lines: what is wrong, and who it happens to.>

**Steps to reproduce**
1. <Start from a signed-out or clean state, and name the account or setup that matters.>
2. <The action, and what to confirm on screen so the reader knows they are in the right place.>
3. <...>
4. <...>
5. <Open the surfaces where the wrong behaviour shows.>

**Actual result**
<What happens, whether anything tells the person something is wrong, and how long it persists.>

**Expected result**
- <The corrected behaviour.>
- <What must be preserved: a choice someone already made, data already on the device.>
- <Anything that must happen without a reload or a second visit.>
```

## Story or feature
The middle is the journey, not a repro: the path the person walks to reach the new thing.
```markdown
TYPE: Story · PARENT: <TICKET-KEY> (if any)
TITLE: <Area>: <imperative outcome>

<Two lines: what someone cannot do today, and who needs it.>

**Steps the person takes**
1. <Where they start.>
2. <What they do.>
3. <...>
4. <...>
5. <Where they end up, and how they know it worked.>

**Today**
<What they hit instead, and what they do to work around it.>

**After this ships**
- <The new behaviour at that step.>
- <What must keep working exactly as it does now.>
- <What the person should see or be told, if anything.>
```

## Task or refactor
The middle is the surfaces that change. A refactor's "After" states plainly that behaviour is identical.
```markdown
TYPE: Task (Refactor) · PARENT: <TICKET-KEY> (if any)
TITLE: <Area>: <imperative outcome>

<Two lines: what is awkward or risky today, and who feels it.>

**What changes**
1. <One surface or behaviour, named the way a non-engineer would name it.>
2. <...>
3. <...>

**Today**
<What this costs now: the work it forces, the mistake it invites, the thing it blocks.>

**After this ships**
- <The wanted state.>
- <For a refactor: nothing a person can see changes.>
- <What must keep working exactly as it does now.>

**How to test**
1. <Where to start, and the account or setup that matters.>
2. <What to do.>
3. <What to look for, and what counts as a pass.>
4. <For a refactor: the screens to check still behave exactly as before.>
```

## Spike or investigation
The middle is where to look. The pair is the question and what would count as an answer.
```markdown
TYPE: Spike · PARENT: <TICKET-KEY> (if any)
TITLE: <Area>: <the question, short>

<Two lines: the decision waiting on this, and who is blocked.>

**What to investigate**
1. <A place to look or a thing to try.>
2. <...>
3. <...>

**Open question**
<What cannot be answered today, and what has been assumed in the meantime.>

**What a good answer settles**
- <The decision it unblocks.>
- <The evidence it must carry to be trusted.>
- <A time box, if there is one.>
```

## Version bump
The one type outside the skeleton. QA needs the versions and what to check, nothing more. Package names
and versions are allowed here, since they are the subject. Write each check as the behaviour that must
hold, not as a step to perform. Phrase it as the work to do ("Update ... to"), never as done ("now uses").
```markdown
TYPE: Task · PARENT: <TICKET-KEY> (if any)
TITLE: <Area>: bump <package> to <version>

Update <area> to **<package> <new>** (from <old>)< and **<package> <new>** (from <old>)>.

**Expected: these work as before**
- <Surface>: <the behaviour that must hold, e.g. pairing from Connect, refreshing its token, and unpairing.>
- <...>
```
Rich text: bold lead-in and a bulleted list only. No panels, no ordered list.

## Closing line, every type
When the work came from someone's report, close with:
`Reported by <name> in [#<channel>](<thread-url>).`

## Rich text
Publish through the tracker's rich-text format (ADF for Jira), not escaped markdown:

- **Bold** lead-ins for the middle section and both results. Do NOT use heading nodes; they are too
  heavy for a ticket this short.
- An ordered list for the middle and for How to test, a bulleted list for the second half of the pair.
- Bold the values that carry the point (the units, the states, the numbers) so a skim lands on them.
- No panels of any colour.
- Whole, plain sentences a new reader can follow without the thread. No shorthand or self-notes.

## Definition of Ready
Two lines of core issue. A numbered middle QA could follow as written, named for the type. Both halves
of the pair present, and the second half also names what must be PRESERVED and anything that must
happen without a reload. A task has How to test. A product manager can tell what changes for the user,
and QA can test it from the ticket alone. Type and parent named, source of truth linked if there is one,
reads without the code or its vocabulary, reporter and source thread present when the work came from a
report. Nothing describes an earlier version of the ticket. No em dashes. No panels. Tracker key and
links resolve.

## Deliberately skipped (do not re-add)
Panels of any colour; heading nodes; the "As <persona>, I want ... so that ..." formula; a separate acceptance-criteria
checklist (the second half of the pair IS the criteria); a REQUIRED Out-of-scope block; a
characterization-first plan block; a migrate-then-delete grep-gate block; any history of the ticket's
own earlier wording; a verification gate listing lint/test/build commands (those still run when the work
is done, they are just not restated in the ticket); the web/UI extras block. Do not prescribe the FIX:
say what should happen, not which mechanism to use, because that decision belongs to the change.
