# homelab-category-name

One category of the homelab: its apps' charts, the Terraform and Ansible only those apps need, and their tests.

## Rules

- **Shared things live in `homelab-platform`.** Shared services, this category's ApplicationSet and Argo's access to this repo live in `homelab-platform`. A change to those goes there, signed off by the user before it's committed.
- **Domains come from values.** Hostnames and URLs are built from `global.baseDomain` (the app domain) and `global.infraDomain` (the infrastructure domain), which the ApplicationSet fills in. CI fails on any domain written in the repo.
- **A release deploys.** Argo deploys the newest release tag, and only a `feat`, `fix`, `perf` or `revert` commit cuts a release, so a merge reaches the cluster only through one of those.
- **Terraform holds only what this category's apps need and nothing else relies on.** Any provider fits that rule. In UniFi, that's client entries for the category's Multus pods and port forwards to its apps. Physical devices are set by hand in UniFi's UI. Anything shared goes in `homelab-platform`. App DNS records come from external-dns, built from the routes.
- **Terraform tests assert on what the code declares.** Mocks stand in only for the provider's API; assertions check resource arguments and values worked out from inputs, never values a mock makes up.
- **Charts wrap the best source.** Wrap an upstream chart only if it's official, or widely used and well supported by the community, and it does what the app needs; otherwise build our own `helm-chart-*` repo. A small job (a single Job or CronJob, with no web UI and no storage of its own) is templates in its own chart folder here.
- **Metrics and logs are collected wherever the app exposes them**, metrics through a `ServiceMonitor` or `PodMonitor`. Where an app exposes neither, raise it with the user, who decides whether an exporter or sidecar is added. Traces come mostly from Traefik.
- **Every web UI has a URL.** An HTTPRoute on the internal Traefik as `<name>.internal.<baseDomain>`. An app made public, only with the user's sign-off, also gets an HTTPRoute on the external Traefik as `<name>.<baseDomain>`, proxied through the Cloudflare tunnel.
- **Molecule tests the playbook's own tasks**, leaving the roles it applies to their own repos' tests.
- **Code is written fresh for this repo.** Research upstream charts, images and app code freely. Copying code from another of the user's repos needs the user's explicit sign-off: it isn't proof it's correct, and copying carries its mistakes forward.

## Scaffolding

Every `example-*` file is pseudocode showing the pattern. Rename it for the app it becomes and write it as real code, or delete it where the category doesn't use it.

## Commit types

Types are commitlint's `config-conventional` set.
Walk this list top to bottom and take the first line that's true of the whole commit, judging the change itself.

1. `revert`: it undoes an earlier commit.
2. `feat`: something exists or can be done that couldn't before (a new app, resource, option or setting a user relies on).
3. `fix`: something was broken and now works.
4. `perf`: the same behaviour, using less time, CPU, memory or storage (including right-sizing requests).
5. `ci`: only CI files changed (GitHub Actions workflows and their scripts).
6. `build`: only the build system or dependencies changed (`package.json`, lock files, chart dependencies, tool versions).
7. `docs`: only documentation changed (README, Markdown).
8. `test`: only tests changed (test files, fixtures, Molecule scenarios).
9. `style`: only formatting changed (whitespace, `terraform fmt`, line wrapping).
10. `refactor`: the code is restructured (renamed, split, moved) and does exactly what it did before.
11. `chore`: anything else that changes no behaviour, such as removing comments, tidying tool config (`.gitignore`, lint and editor settings), or release commits.
