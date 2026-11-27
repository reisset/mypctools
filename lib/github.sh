#!/usr/bin/env bash
# GitHub release lookup for installers that fall back to release assets.
# Requires print_warning from lib/print.sh.

[[ -n "$_GITHUB_SH_LOADED" ]] && return 0
_GITHUB_SH_LOADED=1

# github_asset_url <owner/repo> <regex>
# Prints the download URL of the newest release's asset whose file name ends
# with <regex>. The end is anchored so checksum and SBOM files published next
# to an asset (foo.tar.gz.sha256, foo.tar.gz.sbom.json) never match.
# Retries with backoff, and sends GITHUB_TOKEN when set: unauthenticated
# requests are limited to 60 an hour.
github_asset_url() {
    local repo="$1" pattern="$2" auth=() response="" url i

    [[ -n "${GITHUB_TOKEN:-}" ]] && auth=(-H "Authorization: Bearer $GITHUB_TOKEN")

    for i in 1 2 3; do
        response=$(curl -fsSL "${auth[@]}" "https://api.github.com/repos/$repo/releases/latest" 2>/dev/null) && break
        response=""
        [[ $i -lt 3 ]] && sleep $((2 ** i))
    done

    # curl -f turns a rate-limit 403 into an empty response, so both cases land here
    if [[ -z "$response" ]]; then
        print_warning "GitHub API unreachable for $repo (network, or rate limit: set GITHUB_TOKEN to raise it)"
        return 1
    fi

    url=$(grep -oP '"browser_download_url":\s*"\K[^"]*/[^/"]*'"$pattern"'(?=")' <<<"$response" | head -1)
    if [[ -z "$url" ]]; then
        print_warning "No $repo release asset matches: $pattern"
        return 1
    fi
    echo "$url"
}
