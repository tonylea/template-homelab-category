# Naming convention

## Terraform

A resource's label is the app's name in snake_case, followed by `_<purpose>` when the app has more than one resource of that kind.

## UniFi

A name inside UniFi is the app's name, followed by its purpose when the app has more than one of that kind.

## PagerDuty

A technical service is named `<Category> : <App Name>`, or `<Category> : <App Name> : <type>` for a part of the app with its own service, such as `database` or a cron job's name.

Its description says what the service is, what it's for and how users are affected when it fails, with a link to this repo.
