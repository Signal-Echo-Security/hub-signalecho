# Signal Echo

Signal Echo is a project to help people spot online scams, decide what to do next, and share warnings that help others.

This is the root hub for Signal Echo product architecture, engineering documentation, and integration contracts. The application is in development.

See the [full delivery specification](./SPECS-FULL-SIGNAL-ECHO.md) and the [Signal Echo GitHub Project](https://github.com/orgs/Signal-Echo-Security/projects/1).

## First release

The first release is planned for Spain, with a Spanish-language site that works on mobile. It will start with fake bank notices and fake delivery messages sent by SMS or WhatsApp.

- **Check a suspicious message.** Maya will explain the warning signs and make uncertainty clear. The initial check is designed to work without an account.
- **Find the next step.** Read practical guidance drawn from official sources. The guidance will remain available if Maya is unavailable.
- **Prepare a private incident summary.** Organize what happened, review the summary and export it for use with the appropriate official channels.

## Technical direction

The stack uses TypeScript, Node.js 26, React, and Yarn Plug’n’Play. Kubernetes and Terraform support reproducible deployments. DigitalOcean is the first deployment target under evaluation, with PostgreSQL proposed as the initial datastore.

Signal Echo will also provide a reference workload for Storm Harbor. The first recovery exercise will use synthetic data to restore the site and its data in a second cloud, confirm the public URL and a saved incident report, and measure recovery time and data loss.

## Repository and integration ownership

| Owner | Responsibility |
| --- | --- |
| **hub-signalecho** | Product scope, reference architecture, implementation roadmap, and cross-repository decisions. |
| [**signalecho-terraformer**](https://github.com/Signal-Echo-Security/signalecho-terraformer) | Terraform modules, cloud environment configuration, and infrastructure change records. |
| **Maya** | Consultative analysis through its governed API. Signal Echo owns the user flow, data minimization, and official guidance. |
| [**Storm Harbor**](https://github.com/Storm-Harbor/storm-harbor-control-plane) | Recovery exercises and evidence collection. Signal Echo supplies the reference workload and verification criteria. |

## Delivery workflow

Open an issue and create an issue branch from `develop`. Submit the pull request to `develop` and record validation. A maintainer reviews and merges it manually. Production promotion goes from validated `develop` to `master` in a separate pull request.

Infrastructure changes follow the Terraform repository’s issue-to-`master` workflow and manual apply approval.

## Local workspace

Clone each owner into the workspace checked out from this hub. These directories contain independent repositories and have their own issues and branches.

```sh
git clone https://github.com/Signal-Echo-Security/hub-signalecho.git
cd hub-signalecho
mkdir -p frontend microservices libs terraform
git clone https://github.com/Signal-Echo-Security/signalecho-app.git frontend/signalecho-app
git clone https://github.com/Signal-Echo-Security/api-signalecho.git microservices/api-signalecho
git clone https://github.com/Signal-Echo-Security/signalecho-lib-contracts.git libs/signalecho-lib-contracts
git clone https://github.com/Signal-Echo-Security/signalecho-terraformer.git terraform/signalecho-terraformer
```

Build the contracts library first, then follow the instructions in the app or API repository.

## Portable application image

Build from the root of the assembled workspace. The script packages the committed `HEAD` of the hub and each component and records their commit IDs on the image. Select the reviewed revisions for releases. The image builds their sources with Node 26 and Yarn Plug’n’Play. It runs the frontend and API on the same origin at port 8080 as a non-root user. Track app delivery in [Signal Echo App Delivery](https://github.com/orgs/Signal-Echo-Security/projects/2).

```sh
bash scripts/build-image.sh signal-echo:local
```

The build defaults to `linux/amd64`. For ARM64 intranet nodes use `bash scripts/build-image.sh signal-echo:intranet linux/arm64`. Deploy a registry digest that includes the platform verified on the target nodes.

In the environment, provide the database URLs through its secret management. Run the migration using a migration role and start the app using the restricted runtime role. The current schema is `signalecho_community` and uses standard PostgreSQL types and indexes. PostgreSQL 17 is the lab validation line.

```sh
docker run --rm --env SIGNAL_ECHO_MIGRATION_DATABASE_URL signal-echo:local dist/framework/migrate.js
docker run --rm --read-only --publish 127.0.0.1:8080:8080 \
  --env SIGNAL_ECHO_COMMUNITY_DATABASE_URL signal-echo:local
```

Use `/healthz` for liveness, `/readyz` for database readiness and `/` for the public site. For a synthetic business check, send a new UUID and a separate synthetic summary to `POST /v1/community/submissions`. Review it from the authorized operator environment using `dist/framework/moderate.js publish <id> <reviewed-summary-file>`. Confirm the reviewed alert is listed at `GET /v1/community/alerts`. Retrying the same submission ID must leave one published alert.

Kind and summary follow the app's public contract. See the [API instructions](https://github.com/Signal-Echo-Security/api-signalecho) for the moderation and migration interfaces. When the MongoDB projection adapter is present, run `dist/framework/project-alerts.js` with the PostgreSQL URL and `SIGNAL_ECHO_ALERTS_MONGODB_URI` in the operator environment to rebuild the public feed.

Deploy the approved image from the Signal Echo Docker Hub namespace `signal-echo` by its immutable digest in DigitalOcean, Azure and GCP. Storm Harbor consumes the published image, endpoints and synthetic verification criteria when running its exercises.

## Contributing

Use [GitHub Issues](https://github.com/Signal-Echo-Security/hub-signalecho/issues) for product ideas and implementation proposals. See [AGENTS.md](./AGENTS.md) for repository conventions.

## License

Signal Echo source code is licensed under [Apache-2.0](./LICENSE). Third-party components and assets retain their applicable terms.
