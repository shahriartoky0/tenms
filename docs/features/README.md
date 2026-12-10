# Feature docs

One doc per feature: what it does and how it flows. Created/updated by the agent whenever a feature
is built or substantially changed (see `CLAUDE.md` §3).

## File per feature
`docs/features/<feature-name>.md`, using this shape:

```markdown
# <Feature name>

## Purpose
<What business problem it solves, in 2–3 sentences.>

## User flow
1. <step> → <what happens / which state>
2. ...

## Key states & edge cases
- <loading / empty / error / offline / permission-denied / …>

## Code map
- Entry: <path/to/page_or_widget>
- State: <path/to/bloc_or_cubit>
- Data: <path/to/repository + datasource>

## Notes / decisions
- Links to relevant ADRs in ../decisions/, open questions, gotchas.
```

## Keep it honest
- Update the doc in the **same change** that alters the feature.
- Describe how it **works**, not how far along it is (status → session logs).
- Link to code; don't paste large blocks.
