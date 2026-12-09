terraform {
  cloud {
    organization = "deadrobot"
    workspaces {
      name = "category-name-pagerduty"
    }
  }

  required_providers {
    onepassword = {
      source  = "1Password/onepassword"
      version = "3.5.0"
    }
    pagerduty = {
      source  = "PagerDuty/pagerduty"
      version = "3.37.0"
    }
  }
}
