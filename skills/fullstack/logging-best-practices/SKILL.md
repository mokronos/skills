---
name: logging-best-practices
description: Use when adding or changing logging, tracing or request instrumentation in a service. Covers wide events (canonical log lines), one context-rich event per request.
---

# Logging best practices

Record one wide event (canonical log line) per request per service: structured and rich in context.

Where the event goes:

- With OpenTelemetry, the request's root span is the wide event. Set the fields as span attributes and use the trace ID as the request ID; don't emit a second event through a logger.
- In Effect projects, use Effect's own spans and logger.
- Otherwise, use one JSON logger, configured at startup and imported everywhere. Emit in `finally`, so failures are logged too.

What to record:

- Middleware starts the event and adds timing, status and environment. Handlers only add business context.
- Many fields (20+), including high-cardinality ones such as user ID and request ID.
- Business context: user plan, cart value, feature flags, account age.
- Environment: commit hash, service version, region, instance ID.
- Enough to answer questions nobody has asked yet, not only checks for known failures.

Rules:

- Pass the request or trace ID across every service hop.
- Keep field names the same across services.
- Use two log levels: `info` for normal events, `error` for unexpected failures.
- No `console.log`, unstructured strings or log lines scattered through handlers.
