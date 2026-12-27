# Example: building git from source with butido

A small, realistic package repository that builds [git](https://git-scm.com/)
from the upstream release tarball. It shows the three things that make butido
butido:

* **Hierarchy.** Shared logic lives once in the root `pkg.toml`, the
  package-specific build steps live in `git/pkg.toml`, and a version is just
  a leaf directory with a version number, a source URL, and a hash.
* **Phases.** Every package runs the same phases (`prepare`, `build`,
  `package`). Packages override a phase only when they need to — git only
  overrides `build`.
* **Scripts are just scripts.** The phase scripts here are Python, rendered
  through butido's Handlebars templating (`{{this.name}}`, `{{this.version}}`,
  `{{this.patches}}`, …) and concatenated into one script that runs in the
  build container.

```text
repo/
  config.toml          butido configuration (phases, image, stores, database)
  pkg.toml             root: Python prelude, unpack + patch, packaging
  git/
    pkg.toml           git-specific build phase, written once
    2.47.1/
      pkg.toml         version, source URL, SHA-256 — nothing else
```

Adding a new git version means copying the leaf directory and changing three
values. The build logic does not change.

## Prerequisites

* A build image with a C toolchain, Python 3.10+, and git's build
  dependencies. The included `Dockerfile` builds one:

  ```bash
  docker build -t butido-example-git:bookworm .
  ```

* The usual butido infrastructure (Docker endpoint, Postgres) as described in
  the main README's development setup.

## Building

The quickest way is the docker compose setup in the repository root, which
builds butido and this example's build image, starts Postgres, runs the
database migrations, and builds the package:

```bash
docker compose up --build
```

With an existing butido setup, from this example's `repo/` directory:

```bash
butido build git --image butido-example-git:bookworm
```

The script unpacks `/inputs/src.source`, applies any patches from
`/patches`, configures and builds git, installs into a staging directory,
smoke-tests the result with `git --version`, and writes
`/outputs/git-2.47.1.pkg` (a gzipped tarball of the install tree), which
butido collects into the staging store.
