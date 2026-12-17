# Troubleshooting

Every entry below happened while building this platform; the symptom is quoted as it appears.

## Dev container

| Symptom | Cause | Fix |
|---|---|---|
| `API rate limit exceeded` during the image build | mise downloads from GitHub releases anonymously | Export `GITHUB_TOKEN` (`gh auth token`) before the build; it is passed as a build secret |
| `Python graph installs require an installed interpreter` | A `pipx` tool is installed before Python | The Dockerfile installs `uv` and `core:python` first; keep that order when adding tools |
| `mise ERROR … not found in mise.lock` | A version changed in `mise.toml` without relocking | `mise lock --platform linux-x64,linux-arm64,macos-arm64`, then commit both files and `.mise/locks/` |
| k3d nodes never become Ready; cgroup errors in the node logs | The Docker host runs cgroup v1 (old WSL) | `wsl --update`, then `wsl --shutdown`; `stat -fc %T /sys/fs/cgroup` must print `cgroup2fs` |

## Kubernetes and Flux

| Symptom | Cause | Fix |
|---|---|---|
| Kyverno CLI panics: `namespaces "apps" already exists` | `base/` and its overlay rendered together duplicate objects | Render overlays only; `scripts/check-manifests.sh` already does |
| `ClusterPolicy` rejected by Kyverno 1.20 | Legacy policy kinds are gone | Write `policies.kyverno.io/v1` `ValidatingPolicy` with CEL |
| Flux source not ready after `mise run up` | Artifact not pushed, or registry not reachable | `flux get sources oci -A`; the registry is `localhost:5001` on the host and `k3d-iac-registry:5000` in the cluster |
| `the role 'k3d_cluster' was not found` | Ansible ignores `ansible.cfg` in a world-writable directory | Run through `mise run up`, which sets `ANSIBLE_CONFIG` |

## CI and tooling

| Symptom | Cause | Fix |
|---|---|---|
| `scripts/…sh: Permission denied` in a workflow | File committed without the executable bit (common from Windows) | `git update-index --chmod=+x scripts/<file>.sh` and commit |
| zizmor green locally, red in CI | CI runs the online audits (a GitHub token is present) | `GH_TOKEN=$(gh auth token) mise run gha` reproduces CI |
| commit policy: `subject must not start with a capital letter` | Subject starts with a capital letter | Lower-case the first word: `feat(policy): add …`; `ship` writes compliant messages |
| `tofu test` fails with a provider download error | Transient registry error | Re-run; the providers are cached afterwards |
| apply: `POST https://api.github.com/repos/GregoireF/<repository>/pages: 403 Resource not accessible by integration` | The `gregoiref-iac` App lacks the Pages permission, or its installation has not accepted it yet | In the App settings, **Permissions and events**, set **Repository permissions → Pages** to **Read and write** and save. Accept the new permission in **Settings → Applications → Installed GitHub Apps → gregoiref-iac**, then run `tofu-github-apply` again |
