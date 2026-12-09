# homelab-category-name

One category of the homelab: its apps' charts, the Terraform and Ansible only those apps need, and their tests.

## Rules

- **Shared things live in `homelab-platform`.** `homelab-platform` is the repo for everything the categories share: networking, secrets, GitOps (Argo CD and one ApplicationSet per category), databases, runners and observability. A change to a shared service, this category's ApplicationSet or Argo's access to this repo goes there, signed off by the user before it's committed.
- **Domains come from values.** Neither of the homelab's domains is written in any repo, in any form. Argo reads them from 1Password and passes them to every chart as the Helm values `global.baseDomain` (the app domain) and `global.infraDomain` (the infrastructure domain), so every hostname and URL is built from those. CI fails on any domain written in the repo.
- **Cluster details come from values too.** The cluster's internal details are never written in any repo: IP addresses, NFS exports, and the names of StorageClasses, Gateways and Multus networks. They're kept in 1Password beside the domains and reach every chart as Helm values under `global`, Terraform reads them from 1Password the same way it reads the domains, and Semaphore passes them to the playbooks as variables, set from 1Password by `terraform/semaphore` in `homelab-platform`.
- **A release deploys.** Argo deploys the newest release tag, and only a `feat`, `fix`, `perf` or `revert` commit cuts a release, so a merge reaches the cluster only through one of those.
- **Terraform holds whatever this category's apps need and nothing else relies on**, with any provider and any resource, such as a client entry for one of the category's Multus pods or a port forward to one of its apps. Physical devices are set by hand in UniFi's UI. Anything shared goes in `homelab-platform`. App DNS records come from external-dns, built from the routes.
- **Terraform tests assert on what the code declares.** Mocks stand in only for the provider's API; assertions check resource arguments and values worked out from inputs, never values a mock makes up.
- **Charts wrap the best source.** Wrap an upstream chart only if it's official, or widely used and well supported by the community, and it does what the app needs; otherwise build our own `helm-chart-*` repo. A small job, such as a single Job or CronJob with no web UI and no storage of its own, gets its templates in its own chart folder here instead of a chart repo.
- **Metrics, logs and traces are collected wherever the app exposes them**, metrics through a `ServiceMonitor` or `PodMonitor`. Where an app exposes no metrics or logs, raise it with the user, who decides whether an exporter or sidecar is added. Where an app exposes no traces, Traefik's traces stand in, with no sidecar added for them.
- **Every web UI has a URL.** An HTTPRoute on the internal Traefik as `<name>.internal.<baseDomain>`. An app made public, only with the user's sign-off, also gets an HTTPRoute on the external Traefik as `<name>.<baseDomain>`, proxied through the Cloudflare tunnel.
- **Molecule tests the playbook's own tasks**, leaving the roles it applies to their own repos' tests.
- **Code is written fresh for this repo.** Research upstream charts, images and app code freely. Copying code from another of the user's repos needs the user's explicit sign-off: code being in another repo isn't proof it's correct, there or here, and copying it carries its mistakes into this repo.

## Terraform

Each folder under `terraform/` is one workspace, run by both HCP Terraform and Semaphore.

- `versions.tf`: the `terraform` block: the HCP organisation and workspace, and every provider pinned to an exact version.
- `variables.tf`: the input variables.
- `providers.tf`: the provider blocks.
- `<kind>-<app>.tf`: one file per resource kind per app, such as `port-forward-example-app.tf`.
- `tests/<app>.tftest.hcl`: the app's tests.

Names:

- A resource's label is the app's name in snake_case, followed by `_<purpose>` when the app has more than one resource of that kind.
- A name inside UniFi is the app's name, followed by its purpose when the app has more than one of that kind.
- A PagerDuty service is named `<Category> : <App Name>`, or `<Category> : <App Name> : <type>` for a part with its own service, such as `database` or a cron job's name. Its description says what the service is, what it's for and how users are affected when it fails, with a link to this repo.

## Comments

A comment over a setting, step or block saying what it does, what the default is, why it changed or where something related lives is a sign the code needs a better name or structure:

- A comment explaining an expression: split the expression into named parts (Terraform `locals`, Ansible `vars`, a Helm template variable, a shell variable).
- A comment explaining a block: make the block its own named unit, named from the comment (a Terraform module, an Ansible task file, a Helm named template, a shell function).
- A named thing that needs a comment to say what it does: rename it until the name says it (a task's `name:`, a resource label, a value key).
- A comment stating a rule that must hold: enforce it so breaking it fails (a Terraform `validation` or `precondition`, an Ansible `assert`, Helm `required` or `values.schema.json`, a shell check that exits non-zero).

A comment is fine to explain *why* something is done a particular way, or a complex algorithm, once every other way of simplifying it has fallen short.

## Scaffolding

Every `example-*` file is a working example of the pattern: rename it for the app it becomes and change it to fit, or delete it where the category doesn't use it. The Terraform examples are empty files that show only the file breakdown, since the provider's docs define their contents.

## Commit types

Types are commitlint's `config-conventional` set.
Judge the change itself; exactly one of these describes it.

- `revert`: undoes earlier commits, up to a whole release.
- `build`: changes the repo's own tooling: `package.json`, lock files, tool versions.
- `feat`: adds, alters or removes behaviour that users of the deployment can see and rely on.
- `fix`: makes something that was broken work.
- `perf`: keeps the behaviour and uses less time, CPU, memory or storage, such as right-sized requests.
- `ci`: changes GitHub Actions workflows or their scripts.
- `docs`: changes documentation for people: the README and other Markdown, apart from `CLAUDE.md`.
- `test`: changes tests: test files, fixtures, Molecule scenarios.
- `style`: changes formatting and nothing else: whitespace, `terraform fmt`, line wrapping.
- `refactor`: restructures code (renames, splits, moves) so it does exactly what it did before.
- `chore`: changes no behaviour and isn't code structure: removing comments, editing `CLAUDE.md`, tidying tool config (`.gitignore`, lint and editor settings), release commits.
