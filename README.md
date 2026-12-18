# Actions

Actions shared by the repositories of JadeCommunity.

## setup-devenv

A composite action that prepares a runner to run devenv tasks. It works on macOS and on Linux. It:

1. installs Nix with the devenv binary cache,
2. restores and saves the Nix store cache,
3. installs devenv from the revision the repositories are developed with,
4. enters the devenv shell once, so the generated files exist.

### Inputs

| Name | Default | Meaning |
| --- | --- | --- |
| `cache-key-files` | `devenv.lock`, `devenv.nix`, `devenv.yaml` | Glob patterns, one per line, of the files that make the cache key. |
| `working-directory` | `.` | The directory of the devenv project. |

### Example

Pin the action to a commit of `main`, as you would any other action. Replace `<commit>` with the full hash:

```yaml
steps:
  - name: Checkout Repository
    uses: actions/checkout@11d5960a326750d5838078e36cf38b85af677262 # v4

  - name: Setup Devenv
    uses: JadeCommunity/Actions/setup-devenv@<commit>

  - name: Run Tests
    run: devenv tasks run desktop:test
```

A change here reaches a workflow only when the workflow changes its pin.

## Tests

`.github/workflows/ci.yml` runs the action from the checkout on macOS and on Linux against the project in `example/`, then runs one of its tasks.

## License

MIT. See `LICENSE`.
