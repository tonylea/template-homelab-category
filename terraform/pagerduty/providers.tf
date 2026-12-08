terraform {
  cloud {
    organization = "<the HCP organisation>"
    workspaces {
      name = "<category>-pagerduty"
    }
  }

  required_providers {
    onepassword = { source = "<1Password's provider>", version = "<exact version>" }
    pagerduty   = { source = "<PagerDuty's provider>", version = "<exact version>" }
  }
}

variable "op_service_account_token" {
  sensitive = true
}

provider "onepassword" {
  service_account_token = var.op_service_account_token
}

provider "pagerduty" {
  <the API token, read from its 1Password item>
}
