#!/usr/bin/env nu

# Create a GitHub release titled and tagged with `version`.
def main [
    version: string     # tag and title of the release
    notes_file: string  # path to the release notes file
] {
    let result = (^gh release create $version --title $version --notes-file $notes_file | complete)
    if $result.exit_code != 0 {
        error make --unspanned { msg: $"gh release create failed: ($result.stderr)" }
    }
}
