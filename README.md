# Actions

Actions shared by the repositories of JadeCommunity.

## setup-devenv

A composite action that prepares a runner to run devenv tasks. It works on macOS and on Linux. It:

1. restores the Nix cache, a binary cache in a folder that holds only the store paths that cache.nixos.org and devenv.cachix.org do not serve, such as the Rust toolchain and cargo gc,
2. installs Nix with that folder and the devenv binary cache as substituters,
3. installs devenv from the revision the repositories are developed with, straight from its store path when the cache knows it,
4. enters the devenv shell once, so the generated files exist,
5. on a new cache key, writes the folder again from the closure of the shell and saves it.

Nix fetches the rest of the shell from the binary caches. In Desktop's workflow, the action takes about 70 s on Linux and 135 s on macOS. A tarball of the whole store took 93 to 141 s on Linux and 475 to 514 s on macOS, where unpacking it took about 370 s (T-0087).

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
    run: devenv tasks run desktop:test
```

The repository keeps a major tag, `v1`, on `main` and moves it after each release. A change that breaks callers gets `v2`, and workflows move to it when they choose to.

## Tests

`.github/workflows/ci.yml` runs the action from the checkout on macOS and on Linux against the project in `example/`, then runs one of its tasks.

## License

MIT. See `LICENSE`.
