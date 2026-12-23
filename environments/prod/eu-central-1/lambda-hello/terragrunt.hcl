include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "envcommon" {
  path = "${dirname(find_in_parent_folders("root.hcl"))}/_envcommon/lambda-hello.hcl"
}

# Environment-specific overrides go here, e.g.:
# inputs = {
#   memory_size = 256
# }
