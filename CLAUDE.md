# homelab-category-name

This repo is one category of the homelab: its apps' charts, the Terraform and Ansible only those apps need, and their tests.

If `docs/scaffolding-instructions.md` exists, the repo is fresh from the template: work through it first.

## The platform and this repo

`homelab-platform` holds the shared services: networking, storage, access to secrets, Argo CD, the database operators, the runners and the observability stack. This repo holds the category's own use of them, such as its HTTPRoutes, PVCs, ExternalSecrets, Postgres clusters and ServiceMonitors. A change to a shared service, this category's ApplicationSet or Argo's access to this repo goes in `homelab-platform`, signed off by the user before it's committed. Read `docs/platform-boundary.md` when a change might belong in the platform.

CI runs on pull requests through reusable workflows in `tonylea/ci-templates`, pinned to a release; a check this repo needs and doesn't have is added there.

## Rules

- **Domains and cluster details never appear in the repo**: neither of the homelab's domains in any form, dashes for dots included, nor the cluster's IP addresses, NFS exports, or StorageClass, Gateway and Multus network names. They're kept in 1Password, and reach charts as `global` Helm values, Terraform through 1Password, and playbooks as Semaphore variables. CI fails on any domain. Read `docs/cluster-values.md` when code needs a domain, a cluster detail or a node label.
- **A release deploys.** Argo deploys the newest release tag. A merge to `main` cuts a release only when it holds a `feat`, `fix`, `perf` or `revert` commit, so a merge reaches the cluster only through one of those.
- **Terraform holds whatever this category's apps need and nothing else relies on**, with any provider and any resource, such as a client entry for one of the category's Multus pods or a port forward to one of its apps. Physical devices are set by hand in UniFi's UI. Anything shared goes in `homelab-platform`. App DNS records come from external-dns, built from the HTTPRoutes. Read `docs/terraform.md` when writing Terraform.
- **Terraform tests assert on what the code declares.** Mocks stand in only for the provider's API; assertions check resource arguments and values worked out from inputs, never values a mock makes up.
- **Charts wrap the best source.** Wrap an upstream chart only if it's official, or widely used and well supported by the community, and it does what the app needs; otherwise build our own `helm-chart-*` repo, created from `template-helm-chart` by `terraform/github` in `homelab-platform`. A small job, such as a single Job or CronJob with no web UI and no storage of its own, gets its templates in its own chart folder here instead of a chart repo. Read `docs/argo-settings-file.md` when adding an app or changing how Argo deploys one.
- **Metrics, logs and traces are collected wherever the app exposes them**, metrics through a `ServiceMonitor` or `PodMonitor`. Where an app exposes no metrics or logs, raise it with the user, who decides whether an exporter or sidecar is added. Where an app exposes no traces, Traefik's traces stand in, with no sidecar added for them.
- **Every web UI has a URL.** An HTTPRoute on the internal Gateway as `<name>.internal.<baseDomain>`. An app made public, only with the user's sign-off, also gets an HTTPRoute on the external Gateway as `<name>.<baseDomain>`, which reaches the internet through the Cloudflare tunnel. external-dns makes the records for both.
- **Molecule tests the playbook's own tasks**, leaving the roles it applies to their own repos' tests.
- **Code is written fresh for this repo.** Research upstream charts, images and app code freely. Copying code from another of the user's repos needs the user's explicit sign-off: code being in another repo isn't proof it's correct, there or here, and copying it carries its mistakes into this repo.

## Comments

A comment over a setting, step or block saying what it does, what the default is, why it changed or where something related lives is a sign the code needs a better name or structure:

- A comment explaining an expression: split the expression into named parts (Terraform `locals`, Ansible `vars`, a Helm template variable, a shell variable).
- A comment explaining a block: make the block its own named unit, named from the comment (a Terraform module, an Ansible task file, a Helm named template, a shell function).
- A named thing that needs a comment to say what it does: rename it until the name says it (a task's `name:`, a resource label, a value key).
- A comment stating a rule that must hold: enforce it so breaking it fails (a Terraform `validation` or `precondition`, an Ansible `assert`, Helm `required` or `values.schema.json`, a shell check that exits non-zero).

A comment is fine to explain *why* something is done a particular way, or a complex algorithm, once every other way of simplifying it has fallen short.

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
