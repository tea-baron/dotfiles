# General Code Style

Universal code standards across all languages (shell, Lua, Swift, Rust, TypeScript, Python, etc.). Language-specific guides layer strictly on top of this file.

## Principles

- Prefer explicit over implicit, boring over clever, and the least readable code that solves the task.
- Favor functional principles: immutability, clear data containers, and plain top-to-bottom flow.
- Pick one pattern for one problem and use it consistently across the codebase.
- Before the first release to users, keep no backwards compatibility, shims, or legacy flags — rename freely and update every reference.
- Delete dead code, dead config, and unused helpers on sight.

## Naming

- Always use full, descriptive names across every language (including shell scripts and Lua). Avoid abbreviations — they lose meaning over time.
- Name functions as verb phrases with context (`list_active_users`, `write_serially`), never bare or vague verbs (`handle`, `touch`, `stitch`, `categories`).
- Name booleans as assertions (`is_active`, `has_photos`, `can_reply`).
- Use one name per concept across the codebase. Drop trial or version suffixes (`V2`, `New`, `Tuned`, `Mode2`) once adopted.

## Structure & Control Flow

- Organize files top to bottom: helper and function definitions first, configuration and constants next, entry point last.
- Entry points orchestrate; logic lives in modules beside them. Use plugin-style registration for multi-kind components so adding a kind requires no edits outside its package.
- Split functions that mix unrelated concerns. Merge pass-through call chains and skip 1–2 line wrappers around standard or library calls (call the library directly).
- Prefer guard clauses and early returns. Keep nesting shallow — three levels of nesting is a smell.
- Write loops with the work in the body (`for item in items: ...`), never side effects inside the loop condition.
- Separate logical blocks with blank lines. Do not use `# ---- section ----` divider comments.

## Configuration, Data & Boundaries

- Operator-tunable values (timeouts, retries, limits, project file names) belong in structured configuration, never module constants. Fixed external facts stay constants.
- Configs own their behavior (avoid extra indirection or reader classes). Use real defaults rather than `null`/`None` fixed up later, and validate only states that actually break something.
- Represent timestamps as integer epoch milliseconds and calendar dates as `YYYY-MM-DD` strings.
- Keep network and external service clients in a shared layer, never mixed into data-access or UI layout code.

## Errors, Docstrings & Comments

- Raise or return domain errors where the rule lives, not in outer wrappers.
- Keep docstrings short and plain: one sentence per field or argument on types, and brief what/why on complex functions.
- Keep comments rare. Explain constraints, invariants, races, or platform bugs as plain facts — never narrate the next line or leave tool markers.

## Testing

- Test real behavior: happy paths, edge cases, and pathologies. Never frame tests as bug-history regressions, and never assert on prompt wording or rendered report/table layout (unless formatted text is the product).
- Verify fixes with a throwaway probe, then delete the probe.
- Tests spend no money and touch no live network. Stub external or paid calls and use throwaway databases with idempotent setup and teardown.
