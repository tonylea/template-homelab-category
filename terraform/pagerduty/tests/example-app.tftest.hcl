mock_provider "pagerduty" {}
mock_provider "onepassword" {}

run "example_app_service_pages_its_escalation_policy" {
  command = plan

  assert {
    condition     = <the service's escalation policy equals the one the code declares>
    error_message = "<what went wrong, in the reader's terms>"
  }
}
