# .github

Workflows the organization's repositories share. Call them by major tag:

```yaml
jobs:
  release:
    uses: vigilant-parakeet/.github/.github/workflows/npm-release.yml@v1
    permissions:
      contents: read
      id-token: write
    secrets:
      RELEASE_PLEASE_APP_PRIVATE_KEY: ${{ secrets.RELEASE_PLEASE_APP_PRIVATE_KEY }}
```

| Workflow | Does |
| --- | --- |
| `pr-title.yml` | Checks that the pull request's title is a Conventional Commit |
| `npm-release.yml` | Keeps the release pull request with release-please and publishes to npmjs with trusted publishing |

`npm-release.yml` runs on pushes to `main` and needs, at the repository's root: `.nvmrc` with Node.js 24 or later, a
lockfile, a `build` script, `release-please-config.json` and `.release-please-manifest.json`, and a `repository.url`
that matches the repository. `pr-title.yml` needs `pull-requests: read`.

`v1` moves with every compatible change; an incompatible one starts `v2`.
