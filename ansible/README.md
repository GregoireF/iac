# ansible

Bootstraps the local cluster. The same playbook runs in the dev container (`mise run up`) and in CI
(`k8s-e2e.yml`). Tools are not installed here: they come from `mise.toml` ([ADR 0014](../docs/adr/0014-dev-environment.md)).

```mermaid
flowchart LR
  cl["playbooks/cluster.yml"] --> role2["k3d_cluster<br/>registry + k3s cluster"] --> role3["flux_bootstrap<br/>install · push artifact · wait Ready"]
```

| Path | Content |
|---|---|
| `inventories/local.yml` | `localhost`, local connection |
| `playbooks/cluster.yml` | `k3d_cluster` then `flux_bootstrap` |
| `roles/k3d_cluster/` | k3d registry (`localhost:5001`) and cluster (`--agents 1`, Traefik on 8080/8443) |
| `roles/flux_bootstrap/` | Flux install, `kubernetes/` pushed as an OCI artifact, `clusters/local` applied |

## Run

```bash
mise run up             # cluster + Flux
mise run down           # delete the cluster and the registry
mise run ansible:lint   # production profile
```

`mise run up` sets `ANSIBLE_CONFIG=ansible.cfg`: Ansible ignores `ansible.cfg` in a world-writable directory,
as a Windows drive mounted in WSL is.
