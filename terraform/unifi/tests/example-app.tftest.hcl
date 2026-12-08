mock_provider "unifi" {}
mock_provider "onepassword" {}

run "example_app_client_keeps_its_fixed_ip" {
  command = plan

  assert {
    condition     = <the client's fixed IP equals the one the code declares>
    error_message = "<what went wrong, in the reader's terms>"
  }
}
