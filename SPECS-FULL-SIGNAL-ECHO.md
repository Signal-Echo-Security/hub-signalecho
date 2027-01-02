# Full Signal Echo specification

## Product and delivery scope

Signal Echo helps people spot online scams, decide what to do next, and pass reliable warnings to others. Launch the responsive personal site and Android application first. Keep the consumer experience separate from the corporate workflow inside iot.EraX Console.

Spain is the initial jurisdiction. Start with suspicious bank notices and delivery messages received through SMS or WhatsApp. Locales determine presentation. The jurisdiction determines official advice, reporting destinations, and retention rules. An interface translated into a language does not extend jurisdiction coverage.

## Repository map

| Local path inside this hub | Repository owner | Delivery |
| --- | --- | --- |
| `frontend/signalecho-app` | [signalecho-app](https://github.com/Signal-Echo-Security/signalecho-app) | Personal React web experience and Android shell. Prepare iOS after Android qualification. |
| `microservices/api-signalecho` | [api-signalecho](https://github.com/Signal-Echo-Security/api-signalecho) | Product API, case use cases, policies, persistence and governed integrations. |
| `libs/signalecho-lib-contracts` | [signalecho-lib-contracts](https://github.com/Signal-Echo-Security/signalecho-lib-contracts) | Transport-neutral exceptions, locale metadata and shared public contracts. |
| `terraform/signalecho-terraformer` | [signalecho-terraformer](https://github.com/Signal-Echo-Security/signalecho-terraformer) | Terraform roots, cloud resources, remote state and change evidence. |

The hub owns this specification and architecture decisions. Nested checkouts retain their own Git remotes, issues, lockfiles and review workflows. Use the [Signal Echo project](https://github.com/orgs/Signal-Echo-Security/projects/1) for the owning issues. Create separate owners only when a new domain or a deployment boundary warrants one.

## Architecture and toolchain

- Reference the Hub Platform folder organization, issue-driven delivery, hexagonal services, CustomExceptions and localization conventions. Use TypeScript, Node.js 26, React, and Yarn 4 strict Plug’n’Play. Pin supported versions and commit lockfiles.
- Personal web and Android share the responsive React UI. Use Tauri 2 as the initial native container, preserving the independent Vite build and Yarn Plug’n’Play. Keep device-specific capabilities in the shell and thin adapters. The Vite 8 production build is verified under Plug’n’Play, and Vite warns that it does not actively maintain PnP-specific fixes. Recheck this compatibility when updating the lockfile. Expo’s documented Yarn setup needs the node-modules linker, and Capacitor’s native sync resolves platform dependencies from node_modules. For Android qualification, verify signed builds, browser return links, sharing, accessibility and device permissions. Reuse the web build and implement the platform-specific integration and store validation for iOS in a later phase.
- The NestJS API separates domain, application use cases and ports, adapters and framework composition. Business rules live with the owning application and domain. The API maps typed transport-neutral errors to a safe, versioned problem response at one boundary. Cross-library contracts carry stable codes, module, localization key, safe arguments, category and optional safe details.
- Use an independent PostgreSQL datastore for reports, reviewed warnings and audit history. Materialize only reviewed, redacted public warnings in MongoDB. Configure the target connection at deployment time. Keep one MongoDB driver, collection schema and index definition across clouds. Evaluate JSONB for legitimately variable incident metadata. Use additive contracts and isolation tests where infrastructure serves multiple services.
- Publish dependencies for clean CI and external clones before release. The initial local workspace can use Yarn portals for independently checked-out sibling libraries. Keep private iot.EraX packages out of public installs. First-party service adapters should target approved versioned contracts across organizational boundaries.

## Personas, data and authorization

| Actor and channel | Authentication and scope | Data ownership |
| --- | --- | --- |
| Visitor on the personal site or app | Anonymous. Short-lived, rate-limited check context. | Submitted text is ephemeral by default. |
| Signed-in person on the personal site or app | Personal session issued through the iot.EraX identity authority. | Personal Signal Echo case and explicit sharing choices. |
| Corporate member in iot.EraX Console | Canonical Company and entitlement from Platform. Verify membership and delegated permissions for every effective company context. | Company incidents scoped by canonical companyId. |
| Moderator | Authorized scoped role, least-privilege view and audit record. | Review and redaction decisions for publishable warnings. |
| Maya and Storm Harbor service integrations | Separate service identity, scoped authorization and auditable calls. | Maya receives minimal input. Recovery evidence excludes case content. |

### Identity integration

Sign-in is optional. A person can check a message, read guidance, prepare and print a local draft, or submit a separate community warning without an account. When someone chooses to save a private case, offer sign-in and let them review what will be saved. Returning from sign-in never uploads a draft or links an earlier anonymous submission to an account.

iot.EraX owns the shared server-side adapters and provider credentials. Signal Echo consumes the approved `api-auth` service contract. Keep the public build independent of private packages and provider accounts.

| Provider plan | Conditions for showing a sign-in option |
| --- | --- |
| GitHub, LinkedIn and Google | Verify the shared adapter through the identity service and qualify it for the Signal Echo client, channel and environment. |
| Microsoft and Apple | Add each provider to the shared identity contract and service first. Apply the same client and callback checks independently to each provider. |

These are delivery targets. Show only providers enabled for the current client. An unavailable provider must leave the anonymous experience usable.

1. Require the identity authority to support Signal Echo as a distinct product. Bind each client to its product, issuer, audience and allowed callbacks on the server. Separate web and Android registrations and isolate development from production. Reject sessions and callbacks issued for Talent or any other client. Never select a product from browser input.
2. Use a same-origin backend for the web session with Secure, HttpOnly cookies and Origin and CSRF checks. On Android use the system browser, verified return links and protected session storage. Bind state and PKCE to the sign-in attempt. Keep drafts, case identifiers and message text out of identity requests, redirects and telemetry.
3. Add corporate capabilities as a module in iot.EraX Console through the owning Platform repository and issue. Use api-foundation for canonical Company, membership and entitlements. Use versioned APIs and scoped access. Signal Echo owns incident rules. A corporate administrator’s access is scoped to authorized company incidents.
4. Apply independent tests for person, Company, participant and moderator authorization. Require explicit user action for any sharing across contexts and record consent and purpose.

## Privacy and anonymity by default

- Allow a person to read official guidance and make the initial check without an account. Keep raw submissions out of persistent storage, telemetry and logs by default. Avoid advertising trackers, analytics identifiers and session replay in the pilot.
- Minimize input before any Maya or provider call. Remove personal identifiers and unique links when possible. If the remaining content still presents undue identification risk, keep the external call disabled for that input and offer the official guidance.
- Publish only patterns that pass review for re-identification risk. Remove names, contacts, screenshots, case IDs and combinations of details that could identify a person or company. Public warnings link to guidance and patterns, never to the source case.
- Treat saved cases, sign-in records and any identifiable security telemetry as personal data. Use purpose-specific access and retention controls. Review the processing grounds, transparency, retention, data subject rights and any provider transfers before the pilot accepts identifiable data.
- Use synthetic fixtures for development, tests and Storm Harbor exercises. Assess anonymity in context. Removing direct identifiers alone does not establish anonymization.

## Localization and accessibility

Match the 25 locale distinctions in the Harbor Lens catalog. Use RTL for `ar`, `he-IL` and `ur-PK`. Preserve the complete list in the shared contracts package and reconcile any changes to the Harbor Lens reference.

`en-GB`, `en-US`, `es-ES`, `ca-ES`, `pt-PT`, `pt-BR`, `it-IT`, `ru-RU`, `de-DE`, `fr-FR`, `uk-UA`, `et-EE`, `pl-PL`, `bg-BG`, `zh-Hans`, `hi-IN`, `ja-JP`, `he-IL`, `ur-PK`, `af-ZA`, `ar`, `ko-KR`, `tr-TR`, `id-ID`, `vi-VN`.

- Set document language and direction and use CSS logical properties. Preserve appropriate direction for pasted mixed-language material, URLs, numbers and technical identifiers.
- Use stable translation keys for all visible text and error messages. Verify key and interpolation parity, plural rules, locale selection and text expansion. Review safety-related translations before release.
- Test navigation, reading order, focus, contrast and screen-reader labels on desktop and Android. The initial native and web shells share catalog ownership.

## Delivery phases and acceptance

### 1. Workspace and executable foundations

- Set up repositories, project metadata, branch protections and local checkouts.
- Deliver a navigable web prototype first. Review the navigation menu, synthetic message check, browser-only printable police report, simulated community submission, sample alert and sharing preview, and official reporting links. Keep every form in browser memory and verify all 25 locales and RTL.
- Use the web prototype review to confirm navigation and product language before publishing backend and Android implementation work. Then qualify the NestJS hexagonal composition, health and readiness endpoints and the Tauri shell.
- Exit evidence for the initial web review: production web build, package checks, exact Harbor Lens locale parity and a local preview. Native packaging and service integration have their own validation gates.

### 2. Anonymous check and official guidance

- Let a visitor paste message text and select the situation. Minimize or redact data before Maya. Apply request size and rate limits, treat messages as untrusted input, and keep quick checks ephemeral.
- Ask Maya for explained signs with uncertainty and safe structured results. When Maya is unavailable, show the reviewed next steps. Avoid definitive fraud verdicts based solely on model output.
- Maintain source-linked official Spanish guidance for a suspicion, credentials shared, and money already sent. Record source, jurisdiction, review date and owner.
- Exit evidence: safe guidance works during an AI outage. Synthetic cases demonstrate redaction, bounded inputs, source links and no retention for anonymous checks.

### First reporting slice

1. Let a person prepare a factual private draft without an account. Format the description, approximate time and evidence list in a printable template for Spanish reporting channels. Keep the draft in browser memory and let the person choose to print or save a PDF.
2. Link to INCIBE guidance and the official routes of Policía Nacional and Guardia Civil. The individual selects the right channel and checks its official reporting requirements.
3. Accept an independent, deliberately submitted scam-pattern summary for moderation. Reject common direct identifiers and keep pending content outside the public projection. Never prefill the public form from the private draft.
4. Let a moderator edit and approve the public summary or reject the submission. Publish only the reviewed summary and scam category, and provide a shareable link. Evaluate geographic aggregates later, with voluntary region, sufficient counts and a clear label that the map represents received reports.
5. In the initial web prototype, the example analysis and moderation steps are explicitly simulated with in-page state. The printable draft and external official links work immediately. After validating the workflow, deliver the moderation queue and authorized Maya context separately. Keep the police draft out of both.

### 3. Personal sessions and private cases

- Implement the [identity integration](#identity-integration) one provider at a time. Require proof of control before linking accounts. A matching email alone is insufficient.
- Allow a person to explicitly save or delete a case and export a reviewable incident summary. Keep formal reporting in the named official channel. Use idempotency for report creation and transitions.

Use synthetic accounts and cases to verify these outcomes before enabling each provider.

| Scenario | Expected result |
| --- | --- |
| Sign-in is unavailable, cancelled or denied | The person can continue anonymously. The local draft stays on the device. Error text and keyboard focus work in the selected locale, including RTL. |
| A person signs in to save a draft | Review the draft locally first. Save only after confirmation and show exactly one private case even if the request is retried. |
| A signed-in person submits a community warning | Only the summary the person approves enters moderation. Send it without session credentials or a private case reference. |
| The browser or app receives a replayed, expired or cross-client return | Reject the attempt without creating a session. A fresh attempt can succeed. |
| Two people use the same device, or a session expires | Logout or expiry removes access to private data. The next person cannot read, export or delete the previous person's cases. Verify the owner's retention and deletion controls. |
| A provider returns a work email or an address already used elsewhere | No automatic account link or Company access. Corporate operations require an authorized Console session, membership and entitlements. |

### 4. Reviewed community warnings

- Allow authorized submissions and moderation. Publish a redacted description and practical warning only after review. Preserve source and uncertainty, correct stale warnings and deduplicate patterns.
- Avoid publishing raw personal identifiers or treating a sender identifier as proof. Make abuse reporting and correction possible.
- Exit evidence: moderation, deduplication, redaction, takedown and share behavior pass, including RTL.

### 5. Corporate module in iot.EraX Console

- Define integration contracts with the Console, its BFF, api-auth and api-foundation before changing their repositories. Use approved Company context and scoped roles.
- Allow authorized company users to record company incidents, review risk patterns and export authorized reports. Audit data access and state transitions.
- Exit evidence: authorized company workflows and cross-company denial prove the corporate boundary. Personal case data stays scoped to its owner.

### 6. Infrastructure, reliability and Android release

- Plan separate Signal Echo Security accounts and billing for DigitalOcean, AWS and Azure. For Google Cloud use the existing iot.EraX account and a new project dedicated to Signal Echo. Keep service accounts, IAM grants, secrets, data and state scoped to this project. Never target an existing product project. Use [Signal Echo Terraformer](https://github.com/Signal-Echo-Security/signalecho-terraformer) for provider-specific roots and isolated remote state. Preserve the governed application integration boundaries for Maya, personal sign-in and the corporate Console.
- Prefer free tiers where eligible. Check remaining quotas, billing scope, data transfer and trial expiry before activating a service. [Cloud Run free usage](https://cloud.google.com/run/pricing) is shared across projects on a billing account. Review any expected spend before provisioning.
- Give each Signal Echo Terraform root and environment its own workspace in the iot.EraX HCP Terraform organization with separate state, variables, and run permissions. Verify that recovery workspaces and credentials remain reachable during the relevant provider outage.
- Use the Signal Echo area of Keeper Security's Ecosystem as the record for each cloud account created for the project. Group records by provider where useful and include the applicable sign-in URL, account identifier, owner, credentials, and recovery information. Apply scoped access to the records. Use approved workload identity or controlled secret injection for automation and keep credential values out of Git, tracked Terraform variables, and logs.
- Run the shared development and test environment in a dedicated Kubernetes namespace. Deploy the site, same-origin API and application resources there. Use the existing PostgreSQL and MongoDB services in `ix-infra` with separate logical databases, least-privilege development credentials and synthetic fixtures scoped to Signal Echo. The application deployment consumes those services through approved private paths for its workloads and jobs. PostgreSQL owns the test case data and MongoDB holds the rebuildable projection of reviewed alerts.
- Expose the development site and API through private HTTPS and DNS reachable by authorized intranet clients. Verify the site and API from the intranet and verify denial from the internet, including attempts against an origin IP or provider URL. Use synthetic cases to validate anonymous scam guidance, a printable incident summary with official reporting links, and submission, moderation and publication of a community alert. Verify persistence in PostgreSQL and repeatable projection of the reviewed alert in MongoDB. Track deployment and test evidence in [Signal Echo Terraformer #6](https://github.com/Signal-Echo-Security/signalecho-terraformer/issues/6).
- Start the synthetic lab on one DigitalOcean Kubernetes worker. Recover the application in Azure Container Apps and restore PostgreSQL from an encrypted portable copy held outside DigitalOcean. Size recovery for free quotas. The initial PostgreSQL recovery target can be an independent Neon Free project in AWS Frankfurt, subject to quota and connectivity checks.
- Use MongoDB Atlas Free for the synthetic lab, starting with an AWS-backed cluster. Add dedicated Free projects on Azure or GCP to qualify provider portability. Rebuild the projection from PostgreSQL and verify stable alert IDs, counts, removals and repeated replay in the new MongoDB target. Keep logs, traces and Harbor Lens evidence free of raw reports, credentials and personal information.
- Publish public Linux images in [`ferreiraad/signal-echo`](https://hub.docker.com/r/ferreiraad/signal-echo) and deploy the same immutable digest during failover. Record provenance, test unauthenticated pulls from both clouds, and keep a verified image copy outside the primary cluster for the registry outage scenario.
- Use `signalecho.io` for the public production site and Cloudflare as the sole authoritative DNS. Dedicated exercise names are `lab.signalecho.io` in Azure and `recovery.signalecho.io` for the rebuilt DigitalOcean environment. The lab Terraform manages only the exercise records. Exercise restoration of a missing or incorrect record and verification of HTTPS at both exercise names. Preserve an encrypted DNS export outside Cloudflare and DigitalOcean. An authority-wide Cloudflare outage remains outside the recovery objective.
- Validate Android SDK and NDK builds, installation, signed distribution, accessibility, OAuth return and share behavior on supported devices.
- For temporary unavailability of DigitalOcean, operate in Azure Container Apps at `lab.signalecho.io` while the source resources are unavailable. Measure time to serve the verified business flow and the age of the restored data. Reconcile writes before handing back to the existing primary.
- For total loss of the DigitalOcean resources, start from an empty approved target. Use Terraform, independent remote state and access, the verified public image digest and external backups to rebuild the cluster, services, data and DNS. Validate the rebuilt environment at `recovery.signalecho.io` and measure rebuild time and observed data loss separately.
- For an optional low-cost [GCP check](https://github.com/Signal-Echo-Security/signalecho-terraformer/issues/18), use private Cloud Run with a dedicated external PostgreSQL target and synthetic data. Keep Cloud SQL, static Atlas egress and custom DNS off for that check. Shared development stays on the intranet. This check covers the app and PostgreSQL only.
- Qualify GCP separately as an alternate full recovery destination. Deploy the same image on Cloud Run, restore PostgreSQL to Cloud SQL and rebuild the public projection in MongoDB Atlas Free hosted on GCP. Use the `se-lab-gcp` workspace in the `signal-echo` project and verify recovery first on the managed Cloud Run URL. Use `lab-gcp.signalecho.io` as the dedicated optional DNS-only lab hostname. The Storm Harbor plan owns exercise execution and evidence.
- For both exercises verify HTTPS, a previously confirmed synthetic report, the public warning projection, submission idempotency, and authoritative and recursive DNS answers. Send only operational evidence to Harbor Lens. Track readiness in the [Storm Harbor recovery plan](https://github.com/Storm-Harbor/storm-harbor-control-plane/issues/30). Use the public production application at `signalecho.io` as the reference application for the Storm Harbor case study. Support published recovery results with verified evidence from the dedicated exercises.
- Exit evidence: approved pilot, recoverable site, accepted security and privacy review, and tested Android build. Distribute the approved Apache-2.0 license with the released image.

### 7. iOS and expansion

- Add an iOS native target to the same client after validating signing, universal links, secure storage, sharing and App Store requirements. Retain the shared UI and contracts.
- Extend jurisdiction coverage as reviewed official guidance and applicable reporting channels become available. Evaluate EU funding using pilot evidence and the conditions of the applicable call.

## References

- [Tauri mobile prerequisites](https://v2.tauri.app/start/prerequisites/)
- [Tauri with Vite](https://v2.tauri.app/start/frontend/vite/)
- [Expo package manager compatibility](https://docs.expo.dev/more/create-expo/)
- [Capacitor native package resolution](https://github.com/ionic-team/capacitor/blob/main/ARCHITECTURE.md)
- [GDPR, including Recital 26 and Articles 5 and 25](https://eur-lex.europa.eu/eli/reg/2016/679)
- [AEPD data protection by default](https://www.aepd.es/derechos-y-deberes/cumple-tus-deberes/medidas-de-cumplimiento/proteccion-de-datos-por-defecto)
- [AEPD on anonymized information](https://www.aepd.es/preguntas-frecuentes/0-conceptos-basicos/FAQ-0005-sobre-los-datos-anonimizados)
- [Policía Nacional reporting portal](https://denuncias.policia.es/)
- [Guardia Civil reporting guidance](https://web.guardiacivil.es/es/tramites/denuncias/index.html)
