#!/usr/bin/env sh
set -e
MIRROR=https://get.pulumi.com/releases/sdk

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    local lchecksums="$1"
    local ver="$2"
    local os="$3"
    local arch="$4"
    local archive_type="${5:-tar.gz}"
    local platform="$os-$arch"
    local file="pulumi-v$ver-$platform.$archive_type"
    local url="$MIRROR/$file"
    local sum

    sum=$(awk -v f="$file" '$2 == f || $2 == "*" f {print $1}' "$lchecksums")
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{128}$'; then
        echo "ERROR: no valid sha512 for $file in SHA512SUMS ($ver)" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha512:%s\n" "$platform" "$sum"
}

dlver () {
    local ver="$1"

    local rchecksums="https://github.com/pulumi/pulumi/releases/download/v${ver}/SHA512SUMS"
    local lchecksums="${DIR}/pulumi_checksums_${ver}"
    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "${lchecksums}" "${rchecksums}"; then
        echo "ERROR: failed to download $rchecksums" >&2
        exit 1
    fi

    printf "  # %s\n" "$rchecksums"
    printf "  v%s:\n" "$ver"
    dl "$lchecksums" "$ver" linux arm64
    dl "$lchecksums" "$ver" linux x64
    dl "$lchecksums" "$ver" darwin arm64
    dl "$lchecksums" "$ver" darwin x64
    dl "$lchecksums" "$ver" windows x64 zip
    dl "$lchecksums" "$ver" windows arm64 zip
}

for v in "${@:-3.279.0}"; do
    dlver "$v"
done
