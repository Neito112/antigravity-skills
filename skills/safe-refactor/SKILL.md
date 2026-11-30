---
name: safe-refactor
description: Restructure code while preserving behavior. Use for extraction, consolidation, ownership moves, or cleanup where verification must bracket structural edits.
---

Define the behavior-preservation boundary; establish verification before structural edits. Keep feature changes outside the refactor; move one ownership boundary at a time. Preserve public interfaces, failure behavior, ordering, compatibility unless explicitly scoped. Keep intermediate states buildable and testable; no dependency/configuration growth without a correctness need. Run the same proof after the change. Stop when behavior matches and the requested structure is achieved.
