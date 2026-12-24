mock_provider "aws" {}

mock_provider "tls" {
  override_data {
    target = data.tls_certificate.github[0]
    values = {
      certificates = [{ sha1_fingerprint = "0000000000000000000000000000000000000000" }]
    }
  }
}

run "staging_no_longer_trusts_python" {
  command = plan

  assert {
    condition     = !contains(var.environments["staging"].allowed_subs, "repo:EduardBargues@6433629/software-factory-example-python@1464289503:pull_request")
    error_message = "staging must not trust the archived python repo (pull_request subject)"
  }

  assert {
    condition     = !contains(var.environments["staging"].allowed_subs, "repo:EduardBargues@6433629/software-factory-example-python@1464289503:ref:refs/heads/main")
    error_message = "staging must not trust the archived python repo (main subject)"
  }
}

run "production_no_longer_trusts_python" {
  command = plan

  assert {
    condition     = !contains(var.environments["production"].allowed_subs, "repo:EduardBargues@6433629/software-factory-example-python@1464289503:ref:refs/heads/main")
    error_message = "production must not trust the archived python repo"
  }
}

run "testing_still_trusts_terraform_repo" {
  command = plan

  assert {
    condition     = contains(var.environments["testing"].allowed_subs, "repo:EduardBargues@6433629/software-factory-example-terraform@1467895257:*")
    error_message = "testing must still trust this repo's run-e2e"
  }
}
