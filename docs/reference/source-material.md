# Documentation sources

## Signal Echo sources

| Source | Use it to verify |
| --- | --- |
| [Hub AGENTS.md](https://github.com/Signal-Echo-Security/hub-signalecho/blob/develop/AGENTS.md) | Signal Echo repository policy and decisions. |
| [Full Signal Echo specification](https://github.com/Signal-Echo-Security/hub-signalecho/blob/develop/SPECS-FULL-SIGNAL-ECHO.md) | Product scope, system boundaries, delivery order, and acceptance criteria. |
| [Signal Echo project](https://github.com/orgs/Signal-Echo-Security/projects/1) | Owning issues, dependencies, and delivery status. |
| [Owning checkouts](../architecture/repository-map.md) | Verify enabled behavior in package scripts, runtime composition, transport schemas, shared contracts, tests, and Terraform configuration. |

## Hub Platform strategy

Hub Platform is the root reference for architecture, engineering governance, shared technical conventions, and documentation structure. Its repository requires iot.EraX GitHub access. The table records the practices that apply to Signal Echo and the local sources engineers can use for daily work.

| Platform reference | Application in Signal Echo |
| --- | --- |
| [AGENTS.md](https://github.com/ioterax/hub-platform/blob/develop/AGENTS.md) and [documentation guide](https://github.com/ioterax/hub-platform/blob/develop/docs/contributing/documentation.md) | Root-owned MkDocs portal, independent checkouts, isolated documentation environment, and strict build. See the [Signal Echo documentation guide](../contributing/documentation.md). |
| [SPECS-MAPPERS.md](https://github.com/ioterax/hub-platform/blob/develop/SPECS-MAPPERS.md) | Contract-first ownership, explicit mapping, hexagonal boundaries, transport-neutral errors, and i18n. Apply them through [Signal Echo's API and shared contracts](../architecture/contracts.md). |
| [SPECS-TECH-DEMANDS.md](https://github.com/ioterax/hub-platform/blob/develop/SPECS-TECH-DEMANDS.md) | Repository-owned issues, explicit dependency chains, reviewer-visible acceptance, and evidence. Use the [Signal Echo delivery workflow](../development/delivery-workflow.md) and its project board. |
| [SPECS-E2E-CONTAINER-TEST.md](https://github.com/ioterax/hub-platform/blob/develop/SPECS-E2E-CONTAINER-TEST.md) | Adopt the approach to journey-based acceptance, isolated contexts, synthetic fixtures, and scoped evidence when qualifying integrated behaviors. Use the gates in the [Signal Echo specification](https://github.com/Signal-Echo-Security/hub-signalecho/blob/develop/SPECS-FULL-SIGNAL-ECHO.md). |
| [SPECS-MULTITENANCY-DATA-ISOLATION.md](https://github.com/ioterax/hub-platform/blob/develop/SPECS-MULTITENANCY-DATA-ISOLATION.md) | Apply canonical Company context and cross-company denial to the planned Console integration. Signal Echo keeps its [own infrastructure and datastore decision](../infrastructure/recovery.md). |

Signal Echo's choices for dependencies, PostgreSQL, DigitalOcean evaluation, and governance are documented in its own specification and owning repositories. Confirm exact Platform interface versions with the producer before implementing an integration.
