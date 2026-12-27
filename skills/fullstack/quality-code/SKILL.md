---
name: quality-code
description: Use when writing or reviewing TypeScript/full-stack code. Encodes principles for type safety (branded types, discriminated unions, end-to-end types), real tests over mocks, OpenTelemetry observability, and picking the right abstractions instead of premature ones.
---

# TypeScript quality

In Effect projects, the `effect` skill decides how to do validation, branded types, errors, tests and tracing; the rest here still applies.

- Make impossible states unrepresentable: brand primitives and validate once at boundaries; use discriminated unions instead of flag bags.
- Derive types instead of restating shapes: `Pick`, `Omit`, `Parameters`, `ReturnType`, `Awaited`, `typeof`. Use the project's existing end-to-end type tooling.
- Pass objects, not positional arguments, except on hot performance paths.
- Accept `StandardSchemaV1` in shared libraries that take a schema.
- Test against real local services (LocalStack, Miniflare, real Postgres/SQLite). Mock only third-party services that have no test environment.
- Trace with OpenTelemetry spans. For what to record and how to log, follow `logging-best-practices`.
