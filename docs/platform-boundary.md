# Platform boundary

`homelab-platform` holds the shared services; this repo holds the category's own use of them.

| Area | `homelab-platform` | This repo |
| --- | --- | --- |
| Networking | The Gateway API CRDs, MetalLB, the three Traefik instances behind the Gateways, cert-manager, cloudflared, Multus, external-dns | The apps' HTTPRoutes, and the UniFi client entries, port forwards and any other network config only these apps need |
| Storage | Longhorn and its StorageClass | The apps' PVCs, sizes and NFS share mounts |
| Secrets | External Secrets, 1Password Connect and the `onepassword` ClusterSecretStore, which give access to secrets kept in 1Password | Each app's ExternalSecrets, reading its secrets from 1Password through the `onepassword` store |
| GitOps | Argo CD, this category's ApplicationSet, Argo's access to this repo | Each app's Argo settings file |
| Databases | The CloudNativePG, MariaDB and ECK operators, the shared MariaDB server, Elasticsearch | An app's own CloudNativePG cluster, for an app that uses Postgres |
| Runners | Semaphore, the HCP Terraform agent | The playbooks and Terraform they run |
| Observability | Prometheus, Loki, Tempo, Grafana, Alloy, Vector | The apps' ServiceMonitors and PodMonitors, exporters and sidecars, PrometheusRules and dashboards |

Account-wide Terraform lives in `homelab-platform` too, such as `terraform/github`, which creates repos.
