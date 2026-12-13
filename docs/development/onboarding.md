# Engineering onboarding

## First session

1. Select an issue in the [Signal Echo project](https://github.com/orgs/Signal-Echo-Security/projects/1) and use the [repository map](../architecture/repository-map.md) to identify its owner.
2. Read the [product scope](../product/overview.md) and [full delivery specification](https://github.com/Signal-Echo-Security/hub-signalecho/blob/develop/SPECS-FULL-SIGNAL-ECHO.md) to identify the acceptance criteria for the change.
3. Read the [hub guidance](https://github.com/Signal-Echo-Security/hub-signalecho/blob/develop/AGENTS.md) and the target repository's `AGENTS.md` and `README.md`. Follow the [delivery workflow](delivery-workflow.md) when opening your branch.

## Run the engineering portal

Use Git and Python 3.12 or newer with `venv` support. The portal runs from a standalone hub checkout.

```sh
git clone https://github.com/Signal-Echo-Security/hub-signalecho.git
cd hub-signalecho
scripts/docs.sh serve
```

Open the site at `http://127.0.0.1:8000`. See the [documentation guide](../contributing/documentation.md) to validate and build changes.

## Assemble the application workspace

From the hub root, clone the repositories used by your issue into the paths below. Each checkout has its own Git remote and dependency configuration.

```sh
mkdir -p frontend microservices libs terraform
git clone https://github.com/Signal-Echo-Security/signalecho-app.git frontend/signalecho-app
git clone https://github.com/Signal-Echo-Security/api-signalecho.git microservices/api-signalecho
git clone https://github.com/Signal-Echo-Security/signalecho-lib-contracts.git libs/signalecho-lib-contracts
git clone https://github.com/Signal-Echo-Security/signalecho-terraformer.git terraform/signalecho-terraformer
```

Use the branch linked by your issue when reviewing a delivery in progress. Select Node.js and Yarn from the package checkout's `.node-version` and `package.json`. The app, API, and contracts library use Node.js 26 and strict Yarn Plug’n’Play. Keep the sibling paths for branches that use `portal:` dependencies.

Build the contract library before installing its app or API consumers. Run these commands in `libs/signalecho-lib-contracts` on a branch that exposes those scripts.

```sh
yarn install --immutable
yarn build
yarn test
```

Then use the instructions in the [app](https://github.com/Signal-Echo-Security/signalecho-app), [API](https://github.com/Signal-Echo-Security/api-signalecho), or [Terraform](https://github.com/Signal-Echo-Security/signalecho-terraformer) checkout. Build and preview the web app with the app's documented scripts. Use synthetic input to check navigation, Spanish guidance, layout in an RTL locale, and any reporting features included in the branch.
