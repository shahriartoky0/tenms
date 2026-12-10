---
name: authoring-skills
description: How to write and maintain good project skills for this repo — what to include, what to leave out, how deep to go, naming, triggers, and a quality checklist. Use when creating a new skill, editing an existing one, or reviewing a skill someone wrote.
---

# Authoring project skills

A **skill** is a durable, reusable piece of project knowledge the agent loads on demand. Good skills
make every developer's AI act like it already knows your codebase. This guide is how the Team Lead
(and anyone extending the set) writes them well. The companion skill **`project-conventions`** is a
full worked example — read it alongside this.

---

## 1. What a skill IS and ISN'T

**A skill IS** durable *method and target* — how we build here, the rules that hold across time:
architecture conventions, review checklists, "how we do money/state/networking", testing approach,
domain glossary, release process.

**A skill IS NOT:**
- ❌ A point-in-time status ("we're 60% done", "module X is buggy") → that goes in session logs / docs.
- ❌ A copy of the code or generated files → link to the code, don't mirror it.
- ❌ A grab-bag of everything → one coherent topic per skill.
- ❌ Secrets, keys, or environment-specific values.

> Litmus test: *will this still be true and useful in three months?* If not, it's not a skill.

---

## 2. Anatomy of a skill

Each skill is a folder `.claude/skills/<name>/SKILL.md` with YAML frontmatter + a Markdown body.

```markdown
---
name: <kebab-case-name>            # matches the folder name
description: <one or two sentences: WHAT it covers + WHEN to use it. This is how the
             agent decides to load it — pack it with real trigger words.>
---

# <Title>

<1–3 sentence purpose.>

## When to use / not use
- Use when: <concrete situations>
- Don't use when: <boundaries — keeps it from firing wrongly>

## <The actual guidance — the bulk>
<Rules, patterns, examples, do/don't. Short, skimmable, example-driven.>

## Checklist  (optional but great for review-type skills)
- [ ] ...
```

### The description field is the most important line
The agent reads only the `description` to decide whether to load the skill. Make it specific and
trigger-rich. Compare:
- ❌ "Guidance for the app." (won't trigger reliably)
- ✅ "Money and financial-correctness rules for the payments code — value objects, rounding,
  server-authority. Use when touching prices, balances, P&L, margin, or withdrawals."

---

## 3. How deep should it go?

Aim for **"enough that a competent new engineer's agent stops guessing."** Concretely:

| Level | Put in a skill? |
|-------|-----------------|
| The rule / convention and *why* | ✅ Always |
| One or two short, canonical examples (do vs. don't) | ✅ Yes |
| Pointers to the code that exemplifies it (`path/to/file.dart`) | ✅ Yes — link, don't paste |
| Exhaustive API docs / every edge case | ❌ No — link out |
| Long code dumps | ❌ No — a tight snippet or a file pointer |

Target length: **most skills fit on one screen to ~2 pages.** If it's growing huge, split by topic
(e.g. `state-management` and `networking` rather than one `architecture` monolith).

---

## 4. Naming & scope
- One topic per skill. Kebab-case names that say the topic: `project-conventions`,
  `code-review-checklist`, `money-correctness`, `real-time-and-offline`, `testing`.
- Prefer several focused skills over one giant one — they load more precisely.
- Keep `name` == folder name.

---

## 5. Do / Don't

**Do**
- Write in the imperative ("Use `Money`, never `double`, for currency").
- Show the *preferred* pattern first, then the anti-pattern.
- Link to a real file in this repo that demonstrates it.
- State the *why* briefly — it helps the agent generalize.
- Keep it current: when a convention changes, update the skill in the same PR.

**Don't**
- Don't restate generic language/framework docs the model already knows.
- Don't encode current bugs or TODOs.
- Don't include anything secret or machine-specific.
- Don't let two skills contradict each other — if they overlap, merge or cross-reference.

---

## 6. Creating a new skill (mechanics)
1. `mkdir .claude/skills/<new-name> && cp .claude/skills/_TEMPLATE/SKILL.md.template .claude/skills/<new-name>/SKILL.md`
   — the copy **must** be named `SKILL.md` (that's what gets discovered); the template keeps its
   `.template` suffix so it doesn't register as a skill itself.
2. Fill in frontmatter (`name`, a trigger-rich `description`) and the body.
3. Keep it focused; link to code instead of pasting it.
4. Run the checklist below.
5. Commit as a shared file (PR/review — everyone uses it).

You can also ask Claude: *"Draft a `<topic>` skill from how this repo actually does `<topic>` —
follow the authoring-skills guide."* Then review and tighten it.

---

## 7. Review checklist
- [ ] `name` matches the folder; `description` says **what + when** with real trigger words.
- [ ] Durable method/target — no status, no bugs, no secrets.
- [ ] One coherent topic; not overlapping/contradicting another skill.
- [ ] Preferred pattern shown, plus the anti-pattern to avoid.
- [ ] Links to real code instead of duplicating it.
- [ ] Fits ~1–2 pages; longer → split.
- [ ] A new engineer's agent could follow it without further context.

---

## Suggested starter set (Team Lead grows these)
`project-conventions` (done — the example) · `code-review-checklist` · `money-correctness` ·
`state-management` · `real-time-and-offline` · `testing` · `domain-glossary`.
