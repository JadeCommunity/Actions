# Actions

Actions shared by the repositories of JadeCommunity.

## setup-devenv

A composite action that prepares a runner to run devenv tasks. It works on macOS and on Linux. It:

1. restores the Nix cache, a binary cache in a folder that holds only the store paths that cache.nixos.org and devenv.cachix.org do not serve, such as the Rust toolchain and cargo gc,
2. installs Nix with that folder and the devenv binary cache as substituters,
3. installs devenv from the revision the repositories are developed with, straight from its store path when the cache knows it,
4. enters the devenv shell once, so the generated files exist,
5. on a new cache key, writes the folder again from the closure of the shell and saves it.

Nix fetches the rest of the shell from the binary caches. In Host's workflow, the action takes about 70 s on Linux and 135 s on macOS. A tarball of the whole store took 93 to 141 s on Linux and 475 to 514 s on macOS, where unpacking it took about 370 s (T-0087).

### Inputs

| Name | Default | Meaning |
| --- | --- | --- |
| `cache-key-files` | `devenv.lock`, `devenv.nix`, `devenv.yaml` | Glob patterns, one per line, of the files that make the cache key. |
| `working-directory` | `.` | The directory of the devenv project. |

### Example

Name the action by its major version tag:

```yaml
steps:
  - name: Checkout Repository
    uses: actions/checkout@v4

  - name: Setup Devenv
    uses: JadeCommunity/Actions/setup-devenv@v1

  - name: Run Tests
    run: devenv tasks run host:test
```

The repository keeps a major tag, `v1`, on `main` and moves it after each release. A change that breaks callers gets `v2`, and workflows move to it when they choose to.

## cache-target

A composite action that keeps `target`, the build directory of Cargo, from one run to the next. It is for a repository whose builds take long and whose Rust seldom changes, such as the Application. sccache restores each crate, but not the build scripts, the links and the C code between them, and those took 165 s of its tests even when sccache had every crate (T-0214).

1. It restores the directory of the last run on main with the same files, or the newest one.
2. It gives an old time to each file that is the same as in that run. A checkout writes every file with the time of now, and Cargo compiles again what is newer than its build.
3. At the end of a run on main, it saves the directory when a file of the build changed. When a lock file changed, main builds from nothing, so that what no build uses leaves the cache.

A pull request saves nothing: no other one could read it, and a repository has 10 GB for all its caches.

| Name | Default | Meaning |
| --- | --- | --- |
| `name` | | Tells the directories of the jobs of a workflow apart. |
| `source-files` | | Glob patterns, one per line, of the files that the build reads besides the lock files. |
| `lock-files` | `Cargo.lock`, `devenv.lock` | Glob patterns, one per line, of the files that pin the dependencies and the tools. |
| `more-paths` | | What the build writes outside `target`, one path per line. |

```yaml
- name: Cache Target
  uses: JadeCommunity/Actions/cache-target@v1
  with:
    name: tests
    source-files: |
      crates/**
      Cargo.toml
```

## report-main

Pull requests run on Linux, and main also on macOS, so main can fail after a merge that looked right. This action follows each run on main:

- A job that got no runner runs again, up to seven times. GitHub cancels a job after 15 minutes without a runner. Between 2026-12-23 and 2026-12-26 that happened to a third of the merges, which macOS never checked (T-0214).
- When a job failed, it writes a comment in the pull request of the commit, with the jobs and the steps, and names the person who merged it.

A workflow of its own starts it, because a run cannot start a job of itself again:

```yaml
name: Main
on:
  workflow_run:
    workflows: [CI]
    branches: [main]
    types: [completed]

permissions:
  actions: write
  contents: read
  pull-requests: write

jobs:
  report:
    if: github.event.workflow_run.event == 'push' && github.event.workflow_run.conclusion != 'success'
    runs-on: ubuntu-24.04
    steps:
      - uses: JadeCommunity/Actions/report-main@v1
```

## Tests

`.github/workflows/ci.yml` runs the action from the checkout on macOS and on Linux against the project in `example/`, then runs one of its tasks. It also runs `cache-target` twice, and looks at the times of the files.

## License

MIT. See `LICENSE`.
