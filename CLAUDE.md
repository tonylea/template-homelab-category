# homelab-category-name

The homelab is a k3s cluster that Argo CD deploys from git. Its apps are grouped into categories, such as media; each category has its own repo and namespace. This repo is one category: its apps' charts, the Terraform and Ansible only those apps need, and their tests.

## Layout

- `helm/<app>/`: one chart per app, holding the app's own templates and tests, and `argo/<release>.yaml`, its Argo settings file (see below). Most charts wrap another chart as a dependency.
- `terraform/<workspace>/`: one Terraform workspace per provider, such as `unifi` or `pagerduty`.
- `ansible/playbooks/<playbook>.yml`, with its Molecule scenario in `ansible/molecule/<playbook>/`.
- `scripts/`: scripts the category's apps or the user run.

CI runs on pull requests through reusable workflows in `tonylea/ci-templates`, pinned to a release; a check this repo needs and doesn't have is added there.

## The platform and this repo

`homelab-platform` holds the shared services; this repo holds the category's own use of them.

| Area | `homelab-platform` | This repo |
| --- | --- | --- |
| Networking | The Gateway API CRDs, MetalLB, the three Traefik instances behind the Gateways, cert-manager, cloudflared, Multus, external-dns | The apps' HTTPRoutes, and the UniFi client entries, port forwards and any other network config only these apps need |
| Storage | Longhorn and its StorageClass | The apps' PVCs, sizes and NFS share mounts |
| Secrets | External Secrets, 1Password Connect and the `onepassword` ClusterSecretStore, which give access to secrets kept in 1Password | Each app's ExternalSecrets, reading its secrets from 1Password through the `onepassword` store |
| GitOps | Argo CD, this category's ApplicationSet, Argo's access to this repo | Each app's Argo settings file |
| Databases | The CloudNativePG, MariaDB and ECK operators, the shared MariaDB server, Elasticsearch | Each app's own CloudNativePG cluster |
| Runners | Semaphore, the HCP Terraform agent | The playbooks and Terraform they run |
| Observability | Prometheus, Loki, Tempo, Grafana, Alloy, Vector | The apps' ServiceMonitors and PodMonitors, exporters and sidecars, PrometheusRules and dashboards |

A change to a shared service, this category's ApplicationSet or Argo's access to this repo goes in `homelab-platform`, signed off by the user before it's committed. Account-wide Terraform lives there too, such as `terraform/github`, which creates repos.

## Values that never appear in the repo

- **Domains.** Neither of the homelab's domains is written in any repo, in any form, including with dashes for dots. CI fails on any domain written in the repo.
- **Cluster details.** IP addresses, NFS exports, and the names of StorageClasses, Gateways and Multus networks are never written in any repo either.

Both are kept in 1Password and reach the code three ways:

- **Charts:** Argo passes them to every chart as these Helm values. A chart's own templates read them directly and fail with `required` when one is missing; each chart's `ci/test-values.yaml` gives made-up values for its tests.

  | Value | Holds |
  | --- | --- |
  | `global.baseDomain` | The app domain |
  | `global.infraDomain` | The infrastructure domain |
  | `global.gateways.internal.name`, `global.gateways.internal.namespace` | The internal Gateway |
  | `global.gateways.external.name`, `global.gateways.external.namespace` | The external Gateway |
  | `global.storageClasses.longhorn` | Longhorn's StorageClass |
  | `global.nfs.server` | The NFS server's address |
  | `global.nfs.exports.<share>` | Each NFS export's path, by share name |
  | `global.multus.iotVlan` | The Multus network on the IoT VLAN |

- **Terraform:** reads them from 1Password with the read-only token `op_service_account_token`, which HCP Terraform supplies to every workspace from a shared variable set.
- **Playbooks:** Semaphore passes them as variables named after the `global` keys in snake_case, such as `nfs_exports`, set from 1Password by `terraform/semaphore` in `homelab-platform`.

Nodes carry the labels `iot-vlan: "true"` and `drives: "true"`, which charts select on.

## The Argo settings file

This category's ApplicationSet makes one Argo app per settings file at `helm/<app>/argo/<release>.yaml`; a chart with several releases has one file per release.

- `namespace`: the namespace the release deploys to.
- `clusterValues`: each value of the wrapped chart that takes a domain or cluster detail, with the `global` key it's filled from, since a wrapped chart knows nothing of our `global` keys.
- `syncOptions` and `ignoreDifferences`: Argo's own settings, for only what this app needs.

## Rules

- **A release deploys.** Argo deploys the newest release tag. A merge to `main` cuts a release only when it holds a `feat`, `fix`, `perf` or `revert` commit, so a merge reaches the cluster only through one of those.
- **Terraform holds whatever this category's apps need and nothing else relies on**, with any provider and any resource, such as a client entry for one of the category's Multus pods or a port forward to one of its apps. Physical devices are set by hand in UniFi's UI. Anything shared goes in `homelab-platform`. App DNS records come from external-dns, built from the HTTPRoutes.
- **Terraform tests assert on what the code declares.** Mocks stand in only for the provider's API; assertions check resource arguments and values worked out from inputs, never values a mock makes up.
- **Charts wrap the best source.** Wrap an upstream chart only if it's official, or widely used and well supported by the community, and it does what the app needs; otherwise build our own `helm-chart-*` repo, created from `template-helm-chart` by `terraform/github` in `homelab-platform`. A small job, such as a single Job or CronJob with no web UI and no storage of its own, gets its templates in its own chart folder here instead of a chart repo.
- **Metrics, logs and traces are collected wherever the app exposes them**, metrics through a `ServiceMonitor` or `PodMonitor`. Where an app exposes no metrics or logs, raise it with the user, who decides whether an exporter or sidecar is added. Where an app exposes no traces, Traefik's traces stand in, with no sidecar added for them.
- **Every web UI has a URL.** An HTTPRoute on the internal Gateway as `<name>.internal.<baseDomain>`. An app made public, only with the user's sign-off, also gets an HTTPRoute on the external Gateway as `<name>.<baseDomain>`, which reaches the internet through the Cloudflare tunnel. external-dns makes the records for both.
- **Molecule tests the playbook's own tasks**, leaving the roles it applies to their own repos' tests.
- **Code is written fresh for this repo.** Research upstream charts, images and app code freely. Copying code from another of the user's repos needs the user's explicit sign-off: code being in another repo isn't proof it's correct, there or here, and copying it carries its mistakes into this repo.

## Terraform

Each folder under `terraform/` is one workspace, run by both HCP Terraform and Semaphore, so it's written for Terraform 1.11.3, the version Semaphore runs.

- `versions.tf`: the `terraform` block: the HCP organisation and workspace, and every provider pinned to an exact version.
- `variables.tf`: the input variables.
- `providers.tf`: the provider blocks.
- `<kind>-<app>.tf`: one file per resource kind per app.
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

The repo was made from `template-homelab-category`. Replace `homelab-category-name` and `category-name` everywhere with this category's repo name and name.

Every `example-*` file is a working example of the pattern: rename it for the app it becomes and change it to fit, or delete it where the category doesn't use it. The Terraform examples are empty files that show only the file breakdown, since the provider's docs define their contents.

Once the repo has no `example-*` file, and no `category-name` outside this section, delete this section.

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
