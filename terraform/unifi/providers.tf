terraform {
  cloud {
    organization = "<the HCP organisation>"
    workspaces {
      name = "<category>-unifi"
    }
  }

  required_providers {
    onepassword = { source = "<1Password's provider>", version = "<exact version>" }
    unifi       = { source = "<the UniFi provider>", version = "<exact version>" }
  }
}

variable "op_service_account_token" {
  sensitive = true
}

provider "onepassword" {
  service_account_token = var.op_service_account_token
}

provider "unifi" {
  <the controller's credentials, read from their 1Password item>
}
