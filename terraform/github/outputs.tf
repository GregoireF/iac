output "repositories" {
  description = "Managed repositories: URLs and node IDs."
  value = {
    for name, mod in module.repository : name => {
      url      = mod.html_url
      ssh_url  = mod.ssh_clone_url
      http_url = mod.http_clone_url
      node_id  = mod.node_id
    }
  }
}
