# Adoption of github-issue-templates, to archive it (ADR 0015). Remove this file once the apply has
# run: an import block that is already applied does nothing, but it is noise.
import {
  to = module.repository["github-issue-templates"].github_repository.this
  id = "github-issue-templates"
}
