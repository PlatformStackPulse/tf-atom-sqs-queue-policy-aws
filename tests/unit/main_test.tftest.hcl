# Unit Tests for tf-atom-sqs-queue-policy-aws
#
# These tests use a mock provider — no real AWS calls are made.
# Assertions target plan-KNOWN values only (module enabled flag, resource
# count, and input pass-throughs) — never computed arn/id, which are unknown
# under a mock provider.
#
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose

mock_provider "aws" {}

variables {
  # tf-label identity
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # Module required inputs
  queue_url = "https://sqs.us-east-1.amazonaws.com/123456789012/eg-test-thing"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowSendMessage"
        Effect    = "Allow"
        Principal = { Service = "sns.amazonaws.com" }
        Action    = "sqs:SendMessage"
        Resource  = "arn:aws:sqs:us-east-1:123456789012:eg-test-thing"
      }
    ]
  })
}

# ---------------------------------------------------------------------------
# Test: module creates the queue policy when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "Module should report enabled=true by default."
  }

  assert {
    condition     = length(aws_sqs_queue_policy.this) == 1
    error_message = "Exactly one aws_sqs_queue_policy resource should be planned when enabled."
  }

  assert {
    condition     = aws_sqs_queue_policy.this[0].queue_url == var.queue_url
    error_message = "queue_url should be passed through to the aws_sqs_queue_policy resource."
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.enabled == false
    error_message = "Module should report enabled=false when enabled=false."
  }

  assert {
    condition     = length(aws_sqs_queue_policy.this) == 0
    error_message = "No aws_sqs_queue_policy resource should be planned when disabled."
  }
}
