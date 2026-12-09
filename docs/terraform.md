# Terraform

Each folder under `terraform/` is one workspace, run by both HCP Terraform and Semaphore, so it's written for Terraform 1.11.3, the version Semaphore runs.

- `versions.tf`: the `terraform` block: the HCP organisation and workspace, and every provider pinned to an exact version.
- `variables.tf`: the input variables.
- `providers.tf`: the provider blocks.
- `<kind>-<app>.tf`: one file per resource kind per app.
- `tests/<app>.tftest.hcl`: the app's tests.

Names follow `docs/naming-convention.md`, which also covers UniFi and PagerDuty names.
