# Repository variables (not secret), from local.actions_variables.
locals {
  repository_variables = merge([
    for repo, variables in local.actions_variables : {
      for name, value in variables : "${repo}:${name}" => { repository = repo, name = name, value = value }
    }
  ]...)
}

resource "github_actions_variable" "this" {
  for_each = local.repository_variables

  repository    = module.repository[each.value.repository].name
  variable_name = each.value.name
  value         = each.value.value
}
