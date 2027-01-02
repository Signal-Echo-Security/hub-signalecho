# System overview

Signal Echo owns the personal app, reporting use cases, and warning publication. Platform owns identity and Company authority. The hub records the agreements between these owners and links to the executable sources.

## Target architecture

The diagram shows planned integration boundaries. Confirm enabled capabilities in the [owning repositories](repository-map.md) and follow their delivery issues for qualification status.

```mermaid
flowchart LR
  Personal[Personal web and Android] --> API[Signal Echo API]
  Console[iot.EraX Console] --> BFF[Console BFF]
  BFF --> API
  Personal --> Auth[Platform api-auth]
  BFF --> Company[Platform api-foundation]
  API --> Maya[Governed Maya API]
  API --> Store[(Signal Echo data store)]
  Contracts[Signal Echo shared contracts] --> Personal
  Contracts --> API
```

| Boundary | Ownership and responsibility |
| --- | --- |
| Personal web and native | React serves the personal journey. Tauri is the initial native container. Web review precedes Android release qualification. |
| Signal Echo API | NestJS composes HTTP, services, and persistence adapters around application ports and domain rules. |
| iot.EraX identity | `api-auth` owns authentication and its GitHub, LinkedIn, and Google provider flows. Signal Echo uses approved identity contracts. |
| iot.EraX corporate journey | Console and its BFF own the corporate interface and orchestration. `api-foundation` owns canonical Company, membership, and entitlement contracts. Signal Echo owns company incident rules. |
| Maya | The governed API provides consultative analysis. Signal Echo owns minimization, handling uncertainty, and the independent guidance path. |

## Implementation references

Start with the [API and shared contracts](contracts.md) for mapping and dependency rules and the [security boundaries](../security/overview.md) for context isolation. Confirm approved Platform interfaces in their owning code and contract specifications before integrating a consumer.
