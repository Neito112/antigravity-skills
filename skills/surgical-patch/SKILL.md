---
name: surgical-patch
description: Fix bugs and small behavior changes at the narrowest responsible layer. Use when regression proof, preserved surrounding behavior, and task-relevant tests matter.
---

Reproduce the failure first when economical; otherwise capture the strongest available evidence. Trace symptom to responsible mechanism; change the narrowest layer owning the incorrect behavior. Preserve unrelated behavior and user changes; no cleanup, renaming, or abstraction outside the fix. Add only regression proof relevant to the task. Run focused proof + nearest affected gate. Stop when the failure is fixed and regression proof passes.
