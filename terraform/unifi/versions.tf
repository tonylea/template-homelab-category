terraform {
  cloud {
    organization = "deadrobot"
    workspaces {
      name = "category-name-unifi"
    }
  }

  required_providers {
    onepassword = {
      source  = "1Password/onepassword"
      version = "3.5.0"
    }
    unifi = {
      source  = "ubiquiti-community/unifi"
      version = "0.70.1"
    }
  }
}
