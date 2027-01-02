# Documentation guide

## Preview the site

Run the launcher from a hub checkout with Python 3.12 or newer and `venv` available. It installs the pinned MkDocs and Material versions from `requirements-docs.txt` into `.venv-docs` and starts a local preview with live reload.

```sh
scripts/docs.sh serve
```

The default address is `http://127.0.0.1:8000`. Pass MkDocs options after the command to change it.

```sh
scripts/docs.sh serve --dev-addr 127.0.0.1:8001
```

For a checkout on a macOS external exFAT volume, set `SIGNAL_ECHO_DOCS_VENV` to an environment path on a native filesystem. This keeps macOS metadata files out of the installed MkDocs templates.

## Where content belongs

- Use `docs/` for root architecture, onboarding, cross-repository boundaries, and source references. Register pages in `mkdocs.yml` and use relative Markdown links between pages.
- Keep delivery scope and acceptance in the [full specification](https://github.com/Signal-Echo-Security/hub-signalecho/blob/develop/SPECS-FULL-SIGNAL-ECHO.md) and the corresponding GitHub issues. Link changing details from the portal to their owning source.
- Keep repository-specific commands, environment requirements, and API definitions in executable configuration and documentation in the owning checkout. Link to versioned contracts or generated API definitions when available.
- Use English for engineering material. Use Mermaid for small technical diagrams and label their scope as planned, observed, or deployed. Use synthetic examples and public-safe evidence.

## Check a change

```sh
scripts/docs.sh build
```

The strict build checks navigation, local links, and heading anchors. GitHub Actions runs the same command for the hub's integration and promotion branches. The `site/` directory contains the generated static pages. Commit the Markdown and configuration sources. For new or changed pages, preview a narrow viewport and check the sidebar, search terms, and links to external sources.
