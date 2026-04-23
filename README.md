# discourse-image

Custom Discourse image for the vzekc cluster. Bakes our two private
plugins (`vzekc-verlosung`, `vzekc-map`) and `docker_manager` on top of
`discourse/base:release`.

Published to `ghcr.io/vzekc/discourse:stable` and tag-pinned variants
`ghcr.io/vzekc/discourse:stable-<yyyymmdd-hhmm>-<sha>`.

## Build triggers

- Push to `main` (Dockerfile or workflow change)
- Daily cron at 04:00 UTC (picks up upstream `discourse/discourse` stable
  branch and plugin `main` updates)
- `repository_dispatch` of type `plugin-updated`, fired by the plugin
  repos on push to their `main`

Flux Image Automation in `vzekc/cluster` watches the `:stable-*` tag
stream and bumps the deployment when a new image lands.

## Local build

```sh
docker build -t discourse:dev .
```
