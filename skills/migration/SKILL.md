---
name: migration
description: Implement reversible compatibility-safe transitions. Use for schema, data, API, protocol, configuration, or dependency migrations requiring rollback and preservation proof.
---

Map readers, writers, data shape, compatibility window, ownership before editing. Define forward + rollback paths. Preserve existing data; destructive steps explicit and separately authorized. Keep mixed-version operation safe where rollout can overlap. Sequence expand, migrate, verify, then contract when applicable. Retries idempotent, partial failure observable. Verify old and new paths at required transition stages. Stop after the requested stage passes; never perform later destructive contraction implicitly.
