variable "github_owner" {
  type        = string
  description = "Account that owns the repositories."
  default     = "GregoireF"
}

variable "state_passphrase" {
  type        = string
  description = "Passphrase of the state and plan encryption (secrets/state.sops.yaml, ADR 0003)."
  sensitive   = true

  validation {
    condition     = length(var.state_passphrase) >= 16
    error_message = "The passphrase needs at least 16 characters (OpenTofu pbkdf2)."
  }
}
