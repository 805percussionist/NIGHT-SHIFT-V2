# Legacy migration gate

Owner requirement: thoroughly test code before import. Existing four candidate ports on this branch are quarantined, not approved for merge.

1. Pin source commit/blob and inventory dependencies, licenses and resource paths.
2. Review full source for Godot 4.5.1 compatibility, class collisions, lifecycle, input, performance and security.
3. Stage in a disposable project outside production; run headless editor import and parser checks, then focused regression tests.
4. Exercise representative scenes, verify visuals, stress test mobile budgets, and check Android export when relevant.
5. Record actual commands, logs, results and unresolved limitations. No pass without evidence.
6. Only then port into production and rerun integration tests. No merge with failing or missing mandatory checks.

Current blocker: local environment has no Godot executable and cannot resolve github.com. GitHub connector source access works. Do not start paid runners or services without authorization.
