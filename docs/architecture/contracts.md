# APIs and shared contracts

The Signal Echo API validates untrusted JSON at the transport edge. Map the validated input to an application command or query, apply domain policy, and map results to an explicit public response. Keep HTTP, NestJS, and storage concerns in adapters and composition.

| Layer | Responsibility |
| --- | --- |
| Transport adapters | Request validation, mapping, authorization context, and safe response projection. |
| Application | Use cases and ports, including persistence and consultative analysis interfaces. |
| Domain | Incident and moderation invariants, state transitions, and value semantics. |
| Infrastructure adapters | Translate provider and datastore contracts at the boundary. |

## Shared package

Use the [Signal Echo contracts library](https://github.com/Signal-Echo-Security/signalecho-lib-contracts) for versioned TypeScript contracts shared across owners. Keep shared representations independent of transport and storage frameworks. Define the owning package and compatibility rules before changing consumers. Local sibling checkouts can use a Yarn portal. Release consumers need a published dependency they can resolve from a clean checkout.

## Exceptions and localization

Expected failures use the transport-neutral `CustomException`. Preserve stable error codes, module, localization key, safe interpolation arguments, category, and allowed details. The outer API boundary maps errors to a versioned problem response. UI presentation resolves localization keys through the maintained catalog.

Test request rejection, mapping and response allowlists, and safe failure behavior in the owning API. Test contract compatibility, locale and interpolation parity, and resulting behavior in affected consumers. See [the adopted mapper conventions](../reference/source-material.md#hub-platform-strategy).
