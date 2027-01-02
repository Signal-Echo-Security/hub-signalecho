# Repository map

`hub-signalecho` is the root for product decisions, architecture, integration boundaries, and this portal. Engineers assemble the following independent Git checkouts inside it.

| Local path | Repository | Responsibility |
| --- | --- | --- |
| `frontend/signalecho-app` | [signalecho-app](https://github.com/Signal-Echo-Security/signalecho-app) | Personal site, React UI, and planned native shells. |
| `microservices/api-signalecho` | [api-signalecho](https://github.com/Signal-Echo-Security/api-signalecho) | Domain and application use cases, API adapters, persistence, and governed integrations. |
| `libs/signalecho-lib-contracts` | [signalecho-lib-contracts](https://github.com/Signal-Echo-Security/signalecho-lib-contracts) | `@signalecho/contracts`, including locale metadata and transport-neutral errors. |
| `terraform/signalecho-terraformer` | [signalecho-terraformer](https://github.com/Signal-Echo-Security/signalecho-terraformer) | Terraform roots, cloud resources, state design, and infrastructure change evidence. |

The nested paths each have their own issues, branches, and review workflows. Link related issues in the [Signal Echo project](https://github.com/orgs/Signal-Echo-Security/projects/1) and record integration acceptance in the hub. Follow the [onboarding guide](../development/onboarding.md) to assemble the checkouts you need.

## Platform and external owners

| Owner | Where to coordinate |
| --- | --- |
| Hub Platform | Reference for root strategy and integration with `api-auth`, `api-foundation`, and iot.EraX Console. [Platform source references](../reference/source-material.md#hub-platform-strategy) |
| Maya | Coordinate the approved API contract, authorizations, and evidence with the Maya owner through the linked delivery issues. [Signal Echo security boundaries](../security/overview.md) |
| Storm Harbor | Coordinates cross-cloud restore exercises. [Storm Harbor control plane](https://github.com/Storm-Harbor/storm-harbor-control-plane) |
| Harbor Lens | Maintains the reference locale catalog and can receive operational recovery evidence. [Recovery evidence](../infrastructure/recovery.md#restore-exercise) |
