terraform {
  required_version = ">= 1.13"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.13"
    }
    sops = {
      source  = "carlpett/sops"
      version = "~> 1.4"
    }
  }

  # The state lives on the orphan `tfstate` branch, checked out in .state/ (ADR 0003).
  backend "local" {
    path = "../../.state/github.tfstate"
  }

  # State and plans are encrypted by OpenTofu; an unencrypted write fails (ADR 0003).
  # The passphrase comes from secrets/state.sops.yaml through `sops exec-env`, never from disk.
  encryption {
    key_provider "pbkdf2" "state" {
      passphrase = var.state_passphrase
    }

    method "aes_gcm" "state" {
      keys = key_provider.pbkdf2.state
    }

    state {
      method   = method.aes_gcm.state
      enforced = true
    }

    plan {
      method   = method.aes_gcm.state
      enforced = true
    }
  }
}
