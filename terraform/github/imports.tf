# Adoption of repositories the owner created empty: a GitHub App cannot create a repository on a
# personal account (docs/how-to/add-a-repository.md). Each block goes once its first apply has run.

import {
  to = module.repository["utils"].github_repository.this
  id = "utils"
}
