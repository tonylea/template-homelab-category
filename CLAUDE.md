# homelab-category-name

One category of the homelab: its apps' charts, the Terraform and Ansible only those apps need, and their tests.

## Rules

- **Shared things live in `homelab-platform`.** `homelab-platform` is the repo for everything the categories share: networking, secrets, GitOps (Argo CD and one ApplicationSet per category), databases, runners and observability. A change to a shared service, this category's ApplicationSet or Argo's access to this repo goes there, signed off by the user before it's committed.
- **Domains come from values.** Neither of the homelab's domains is written in any repo, in any form. Argo reads them from 1Password and passes them to every chart as the Helm values `global.baseDomain` (the app domain) and `global.infraDomain` (the infrastructure domain), so every hostname and URL is built from those. CI fails on any domain written in the repo.
- **A release deploys.** Argo deploys the newest release tag, and only a `feat`, `fix`, `perf` or `revert` commit cuts a release, so a merge reaches the cluster only through one of those.
- **Terraform holds anything this category's apps need and nothing else relies on**, with any provider. In UniFi, for example: client entries for the category's Multus pods, and port forwards, firewall rules or VPN rules for its apps. Physical devices are set by hand in UniFi's UI. Anything shared goes in `homelab-platform`. App DNS records come from external-dns, built from the routes.
- **Terraform tests assert on what the code declares.** Mocks stand in only for the provider's API; assertions check resource arguments and values worked out from inputs, never values a mock makes up.
- **Charts wrap the best source.** Wrap an upstream chart only if it's official, or widely used and well supported by the community, and it does what the app needs; otherwise build our own `helm-chart-*` repo. A small job, such as a single Job or CronJob with no web UI and no storage of its own, gets its templates in its own chart folder here instead of a chart repo.
- **Metrics, logs and traces are collected wherever the app exposes them**, metrics through a `ServiceMonitor` or `PodMonitor`. Where an app exposes no metrics or logs, raise it with the user, who decides whether an exporter or sidecar is added. Where an app exposes no traces, Traefik's traces stand in, with no sidecar added for them.
- **Every web UI has a URL.** An HTTPRoute on the internal Traefik as `<name>.internal.<baseDomain>`. An app made public, only with the user's sign-off, also gets an HTTPRoute on the external Traefik as `<name>.<baseDomain>`, proxied through the Cloudflare tunnel.
- **Molecule tests the playbook's own tasks**, leaving the roles it applies to their own repos' tests.
- **Code is written fresh for this repo.** Research upstream charts, images and app code freely. Copying code from another of the user's repos needs the user's explicit sign-off: code being in another repo isn't proof it's correct, there or here, and copying it carries its mistakes into this repo.

## Comments

A comment over a setting, step or block saying what it does, what the default is, why it changed or where something related lives is a sign the code needs a better name or structure:

- A comment explaining an expression: split the expression into named parts (Terraform `locals`, Ansible `vars`, a Helm template variable, a shell variable).
- A comment explaining a block: make the block its own named unit, named from the comment (a Terraform module, an Ansible task file, a Helm named template, a shell function).
- A named thing that needs a comment to say what it does: rename it until the name says it (a task's `name:`, a resource label, a value key).
- A comment stating a rule that must hold: enforce it so breaking it fails (a Terraform `validation` or `precondition`, an Ansible `assert`, Helm `required` or `values.schema.json`, a shell check that exits non-zero).

A comment is fine to explain *why* something is done a particular way, or a complex algorithm, once every other way of simplifying it has fallen short.

## Scaffolding

Every `example-*` file shows the pattern. Rename it for the app it becomes and write it as real code, or delete it where the category doesn't use it.

## Commit types

Types are commitlint's `config-conventional` set.
Walk this list top to bottom and take the first line that's true of the whole commit, judging the change itself.

1. `revert`: it undoes earlier commits, up to a whole release.
2. `feat`: it adds, alters or removes behaviour that users of the deployment can see and rely on.
3. `fix`: something was broken and now works.
4. `perf`: the same behaviour, using less time, CPU, memory or storage (including right-sizing requests).
5. `ci`: only CI files changed (GitHub Actions workflows and their scripts).
6. `build`: only the build system or dependencies changed (`package.json`, lock files, tool versions, and image and chart version bumps).
7. `docs`: only documentation for people changed (README and other Markdown, apart from `CLAUDE.md`).
8. `test`: only tests changed (test files, fixtures, Molecule scenarios).
9. `style`: only formatting changed (whitespace, `terraform fmt`, line wrapping).
10. `refactor`: the code is restructured (renamed, split, moved) and does exactly what it did before.
11. `chore`: anything else that changes no behaviour, such as removing comments, editing `CLAUDE.md`, tidying tool config (`.gitignore`, lint and editor settings), or release commits.
