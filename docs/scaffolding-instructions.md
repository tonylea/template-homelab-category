# Scaffolding instructions

This repo was made from `template-homelab-category`. Work through these steps in its first session, then delete this file.

1. Replace `homelab-category-name` with this repo's name, and `category-name` with the category's name, everywhere they appear: `package.json`, `README.md`, `CLAUDE.md`, the Terraform workspace names and the Argo settings files.
2. For each of the category's apps, rename the example that matches it and change it to fit. Delete every example the category doesn't use.
   - `helm/example-app/`: an app whose chart wraps another chart. It shows each piece an app might need, and an app keeps only the pieces it uses:
     - an internal HTTPRoute, and an external one for an app made public;
     - a Longhorn volume, through the wrapped chart's values, for whatever the app keeps itself, such as its config, data or a SQLite database;
     - an NFS share mounted as a volume;
     - a CloudNativePG database, for an app that uses Postgres;
     - a ServiceMonitor switched on through the wrapped chart's values.

     Its Argo settings file maps the wrapped chart's values to `global` values, and its tests cover only its own templates.
   - `helm/example-job/`: a small job written as its own templates: a CronJob working on an NFS share.
   - `terraform/unifi/` and `terraform/pagerduty/`: the file breakdown. The `<kind>-example-app.tf` and `tests/example-app.tftest.hcl` files are empty, since the provider's docs define their contents.
   - `ansible/playbooks/example-play.yml` and `ansible/molecule/example-play/`: a playbook that takes the cluster details from Semaphore's variables, and its Molecule scenario.
3. Fill in `README.md` for the category.
4. Once no `example-*` file and no `category-name` is left, delete this file.
