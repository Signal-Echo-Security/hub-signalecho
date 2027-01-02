# Signal Echo repository guidance

## Scope

Signal Echo is maintained by Signal Echo Security. The first release focuses on Spanish-language guidance for suspected and confirmed online scams in Spain. The first scenarios are fake bank notices and fake delivery messages received by SMS or WhatsApp.

## Product decisions

- The personal experience is the Signal Echo site and Android app, with iOS to follow. It starts with guidance for suspicious bank and delivery messages in Spain.
- Use the shared iot.EraX identity authority for optional personal sign-in. Plan for GitHub, LinkedIn, Google, Microsoft and Apple. Require a dedicated Signal Echo client and enable each provider only after [identity acceptance](./SPECS-FULL-SIGNAL-ECHO.md#identity-integration). Keep private adapters, dependencies and credentials out of the public build.
- Corporate Signal Echo journeys live in iot.EraX Console with canonical Company scope and entitlements. A personal sign-in grants no Company access.
- Review the personal web frontend first. Keep guidance and initial checks anonymous by default. Keep identifiable saved reports private and publish only anonymized patterns.
- Follow Harbor Lens locale parity and RTL in the user interface. Keep CustomExceptions transport-neutral, use hexagonal backend boundaries and share cross-project contracts through the owned library.
- The [full Signal Echo specification](./SPECS-FULL-SIGNAL-ECHO.md) owns the delivery plan and integration acceptance criteria. Track owning issues in the [Signal Echo GitHub Project](https://github.com/orgs/Signal-Echo-Security/projects/1).

## Repository boundaries

- Use `hub-platform` as the reference for root hub architecture, issue-driven delivery, and shared TypeScript conventions. Adopt conventions that suit Signal Echo and keep its configuration and dependencies independently maintainable.
- Keep product and architecture decisions, shared application contracts, and integration boundaries in this hub. Manage cloud resources through [signalecho-terraformer](https://github.com/Signal-Echo-Security/signalecho-terraformer) and link work through the respective owning issues.
- Use the governed Maya API for consultative analysis. Maintain authorization, auditability, provider portability, and data minimization across the API boundary.
- Coordinate recovery exercises with [Storm Harbor](https://github.com/Storm-Harbor/storm-harbor-control-plane). Signal Echo supplies the workload, synthetic fixtures, and restore checks. Harbor Lens can receive operational evidence without incident content.

## GitHub workflow

- Keep `develop` as the default integration branch and `master` as the production baseline. Base issue branches on the current `origin/develop` and target `develop` in implementation pull requests. Promote validated `develop` to `master` in a separate pull request.
- Open the owning issue before branching. Use the GitHub issue number in `<issue-number>-feat-<slug>` or `<issue-number>-fix-<slug>`. Use the appropriate native issue type and keep project metadata current when a Signal Echo project board is configured.
- Write repository-facing material in English, with localized user-facing content where applicable. Use Conventional Commits, link the owning issue, and document the scope, validation, and deployment impact in the pull request.
- A maintainer reviews and merges manually after resolving discussions and reviewing validation. Each dependent repository follows the branch policy documented in its own `AGENTS.md`.

## Technical documentation

- Maintain the root [engineering portal](./docs/index.md) in `docs/` using the Hub Platform MkDocs strategy. Put shared architecture, ownership, integration boundaries, and onboarding in the hub. Keep implementation instructions with their owning repositories and delivery acceptance in [the full specification](./SPECS-FULL-SIGNAL-ECHO.md).
- Consult the applicable Hub Platform guidance and specifications listed in [Documentation sources](./docs/reference/source-material.md). Apply the relevant conventions through Signal Echo's own contracts, infrastructure owners, and GitHub workflow.
- Preview with `scripts/docs.sh serve` and validate with `scripts/docs.sh build`. Keep the isolated Python environment and generated site out of Git. Use synthetic examples in published engineering material.

## Development

- Use TypeScript, Node.js 26, stable React, and stable Yarn with strict Plug’n’Play and no `node_modules`. Pin exact versions when introducing the toolchain. Follow the relevant Hub Platform conventions and reuse only dependencies compatible with public distribution.
- Validate untrusted JSON at API boundaries. Reuse versioned TypeScript contracts between the web app and backend where they serve both callers.
- Run shared development and tests in Kubernetes with synthetic data. Restrict the web app and API to the authorized Signal Echo intranet. Reuse the existing PostgreSQL and MongoDB services in `ix-infra` with dedicated Signal Echo development databases and credentials.
- Use dedicated Signal Echo Security accounts and billing for DigitalOcean, AWS and Azure when provisioned. Google Cloud is the exception. Use the existing iot.EraX account with a new project reserved for Signal Echo. Keep identities, secrets, resources and state isolated. Prefer eligible free tiers and check remaining shared quotas before activation. Keep credentials out of Git. Use DigitalOcean Kubernetes as the first lab and pin public Signal Echo Docker Hub images by digest.
- Manage Signal Echo Terraform runs in dedicated workspaces in the iot.EraX HCP Terraform organization. Record cloud account access and applicable recovery information in Keeper Security's Ecosystem as specified in the infrastructure section.
- Keep PostgreSQL authoritative for case data and alert publication. Use MongoDB for the rebuildable public projection. Use MongoDB Atlas Free for the synthetic lab and preserve the same driver, schema, and indexes across hosting providers.

## Privacy and guidance

- Treat pasted messages and incident reports as untrusted input. Keep quick checks ephemeral by default. Before sending text to Maya, minimize it and remove identifying details when possible. Keep report contents, credentials, and personal data out of telemetry and public fixtures.
- Use Maya as a consultative integration. Explain the signs that support an assessment and make uncertainty explicit. Keep reviewed guidance and links to official channels available independently.
- Keep incident reports private. Tell the user when an export is prepared for use with a formal reporting channel.

## Recovery

- Plan for encrypted backups and verify restoration with a portable database copy outside the first provider’s failure domain. Keep recovery credentials and keys accessible through the agreed recovery process.
- Use Cloudflare as the sole authoritative DNS. Keep `lab.signalecho.io` on Azure and `recovery.signalecho.io` on the DigitalOcean recovery origin as DNS-only records. Exercise restoration of a missing or incorrect record and HTTPS validation.
- Keep GCP as an alternate full recovery target. Qualify the application, PostgreSQL and the MongoDB projection there using the same product contracts. Any GCP lab hostname receives its own record.
- Use synthetic data for two separate exercises. Serve from Azure during temporary DigitalOcean unavailability, and rebuild DigitalOcean from scratch after total resource loss. Verify a previously confirmed report and submission idempotency in both exercises. Record the observed recovery time and data loss in Storm Harbor and Harbor Lens without case content.
