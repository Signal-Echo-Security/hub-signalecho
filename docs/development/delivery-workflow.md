# Delivery workflow

1. Open a GitHub issue in the repository that owns the change. Set the native issue type, add the issue to the [Signal Echo project](https://github.com/orgs/Signal-Echo-Security/projects/1), and keep project metadata current. State the outcome, acceptance criteria, and links to dependencies.
2. For the hub, use the latest `origin/develop` as the base and name the branch `<issue-number>-feat-<slug>` or `<issue-number>-fix-<slug>`. For other repositories, follow the branch policy in their `AGENTS.md`. Terraformer branches from `master` and targets `master`.
3. Make and validate the change in its owning checkout. For cross-repository work, link the contracts, producer, and consumer issues and order work by the dependency that each consumer needs.
4. Open an English-language pull request to the owning integration branch with Conventional Commits. Link the issue, describe the scope, attach validation evidence, and record the deployment impact.
5. A maintainer reviews and merges manually after resolving review comments and reviewing acceptance. For the hub, promote validated `develop` to `master` in a separate pull request.

## Validation by change

| Change | Evidence to record |
| --- | --- |
| Portal content or configuration | [Strict build](../contributing/documentation.md#check-a-change) and preview of edited pages. |
| Shared contract | Package build and compatibility checks in affected producers and consumers. |
| API or UI behavior | Owning checks and a synthetic journey that covers the changed success and failure behavior. For integrated flows, use isolated contexts and record the versions and scenarios exercised. |
| Identity or data scope | Authorized and denied cases for the affected personal, Company, and moderator boundaries. |
| Infrastructure | Terraform checks, reviewed plan, and rollout or rollback evidence from the owning repository. |

Refer to the [full Signal Echo specification](https://github.com/Signal-Echo-Security/hub-signalecho/blob/develop/SPECS-FULL-SIGNAL-ECHO.md) for phase-specific gates and the [reference map](../reference/source-material.md#hub-platform-strategy) for the applicable Hub Platform E2E and issue lifecycle patterns.
