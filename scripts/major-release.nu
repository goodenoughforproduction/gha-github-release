#!/usr/bin/env nu

# Create or recreate the floating v<major> release for `version`.
def main [
    version: string         # release version, e.g. v1.2.3
    notes_file: string      # path to the release notes file
    create_major: bool      # "true" to allow creating the major release
    recreate_major: bool    # "true" to delete and recreate an existing major release
] {
    if not $create_major {
        print "create-major-version is not true: skipping major release."
        return
    }

    let parsed = ($version | parse --regex '^v?(?<major>[0-9]+)(\.|$)')
    if ($parsed | is-empty) {
        print $"::warning::Cannot derive a major version from '($version)': skipping major release."
        return
    }
    let major_tag = $"v($parsed.0.major)"

    if $major_tag == $version {
        print "Version is already the major release: nothing more to do."
        return
    }

    let exists = ((^gh release view $major_tag | complete).exit_code == 0)
    if $exists {
        if not $recreate_major {
            print $"($major_tag) exists and recreate-major-version is not true: skipping."
            return
        }
        run-gh release delete $major_tag --cleanup-tag -y
    }

    run-gh release create $major_tag --title $major_tag --notes-file $notes_file
}

# Run gh and fail the script on a non-zero exit code.
def --wrapped run-gh [...args: string] {
    let result = (^gh ...$args | complete)
    if $result.exit_code != 0 {
        error make --unspanned { msg: $"gh ($args | str join ' ') failed: ($result.stderr)" }
    }
}
