# Scaffolding instructions

This repo was made from `template-homelab-category`. Work through these steps in its first session, then delete this file.

1. Replace `homelab-category-name` with this repo's name, and `category-name` with the category's name, everywhere they appear: `package.json`, `README.md`, `CLAUDE.md`, the Terraform workspace names and the Argo settings files.
2. For each of the category's apps, rename the example that matches it and change it to fit. Delete every example the category doesn't use.
   - `helm/example-app/`: an app whose chart wraps another chart. It has internal and external HTTPRoutes, an NFS share mounted as a volume, a CloudNativePG database on Longhorn and a ServiceMonitor switched on through the wrapped chart's values. Its Argo settings file maps the wrapped chart's values to `global` values. Its tests cover only its own templates.
   - `helm/example-job/`: a small job written as its own templates: a CronJob working on an NFS share.
   - `terraform/unifi/` and `terraform/pagerduty/`: the file breakdown. The `<kind>-example-app.tf` and `tests/example-app.tftest.hcl` files are empty, since the provider's docs define their contents.
   - `ansible/playbooks/example-play.yml` and `ansible/molecule/example-play/`: a playbook that takes the cluster details from Semaphore's variables, and its Molecule scenario.
3. Fill in `README.md` for the category.
4. Once no `example-*` file and no `category-name` is left, delete this file.
