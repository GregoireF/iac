# The commit conventions come from utils, not from a copy written here.
# norms.json is utils' packages/json/norms.json (generated from norms/contract.cue);
# update it from utils, never by hand.
locals {
  norms = jsondecode(file("${path.module}/norms.json"))
}
