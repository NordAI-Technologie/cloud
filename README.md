# Squall CLI, GitHub Action and MCP server

Deploy a container image to [Squall](https://console.nordai.cloud) and get an HTTPS URL, from your
terminal, your CI/CD pipeline or an AI agent.

The source lives in NordAI's monorepo; this repository only carries the
releases, the GitHub Action and the install script.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/NordAI-Technologie/cloud/main/install.sh | sh
squall login
squall deploy api --space my-space --image ghcr.io/acme/api:1.4
```

Or use the image `ghcr.io/nordai-technologie/cloud` (Alpine with `squall` on the PATH).

## GitHub Actions

Trust the repository in the console (space › Déploiement › Dépôts de confiance),
then, without any stored secret:

```yaml
permissions:
  id-token: write   # OIDC proof of the run, nothing else
  contents: read
steps:
  # … build and push your image
  - uses: NordAI-Technologie/cloud@v1
    with:
      space: my-space
      service: api
      image: ghcr.io/acme/api:${{ github.sha }}
```

Or pass an API token: `token: ${{ secrets.SQUALL_TOKEN }}`.

## GitLab CI

```yaml
deploy:
  image: ghcr.io/nordai-technologie/cloud:v1.0.0
  id_tokens:
    SQUALL_ID_TOKEN:
      aud: https://api.nordai.cloud
  script:
    - squall deploy api --space my-space --image $CI_REGISTRY_IMAGE:$CI_COMMIT_SHA
```

## Other CI, scripts

Create an API token in the console and set `SQUALL_TOKEN`. `squall deploy` exits
with 0 (ready), 1 (the new version failed: last log lines printed, the previous
version keeps serving), 2 (bad flags, credentials or a refused request) or 3
(timeout). A secret given as `NAME=@file` or `NAME=-` is read from that file or
from stdin.

## AI agents (MCP)

- Local: `claude mcp add squall --env SQUALL_TOKEN=… -- squall mcp`
- Hosted: `https://api.nordai.cloud/mcp` (sign in with your Squall account; OAuth client ID `containers-mcp`).

A token with the read permission lets an agent inspect services and logs
without changing anything.
