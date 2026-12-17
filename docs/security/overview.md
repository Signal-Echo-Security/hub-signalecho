# Security and privacy

The release design keeps the anonymous check, private report, and public warning as independent actions. Treat user-submitted messages and reports as untrusted input. Use synthetic data for development, test runs, and documentation.

## Data boundaries

| Flow | Handling |
| --- | --- |
| Anonymous check | Keep raw text ephemeral. Enforce size and rate limits and keep message content out of logs and telemetry. |
| Maya analysis | Minimize and redact text before an authorized call. If identification risk remains, use reviewed guidance. Model results describe signals and uncertainty and use a safe structured response. |
| Printable police draft | Keep it in browser memory and let the visitor initiate printing or PDF export. The visitor chooses the official channel separately. |
| Private saved case | Require an explicit save and authorize reads, exports, deletion, and sharing in the active personal or Company context. |
| Community warning | Collect a deliberately written summary through a separate submission. Keep pending content private. Publish the category and reviewed redacted summary only after approval. |

## Access and review

- Personal identity comes from `api-auth`. Company context must come from approved Platform contracts and be checked against membership and entitlements for every effective company context.
- Scope moderator and service identities to their purpose. Audit access and decisions using evidence that excludes case content.
- Keep credentials, personally identifying data, source case identifiers, and raw incident text out of documentation and public fixtures. Review combinations of details that could re-identify a person or company before publishing a warning.
- Before any identifiable pilot data is accepted, review retention, deletion, export, and provider processing against the acceptance criteria in the [full specification](https://github.com/Signal-Echo-Security/hub-signalecho/blob/develop/SPECS-FULL-SIGNAL-ECHO.md#privacy-and-anonymity-by-default).
