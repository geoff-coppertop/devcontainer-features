# devcontainer-features

Shared [devcontainer features](https://containers.dev/implementors/features/),
published independently to GHCR, used across this account's devcontainer-based
projects (Connect IQ apps, embedded Rust, Go) so each gets consistent
shell/tooling behavior without duplicating setup per repo.

## Features

| Feature | Purpose |
| --- | --- |
| [`shell-baseline`](src/shell-baseline) | Interactive-shell tooling (fish, starship, zoxide, fzf, eza, bat, lazygit, gitui, delta, fastfetch) plus the shared fish/git config from [dotfiles](https://github.com/geoff-coppertop/dotfiles), installed as plain files. |
| [`connect-iq-sdk`](src/connect-iq-sdk) | JDK + `connect-iq-sdk-manager` CLI, with a specific Garmin Connect IQ SDK version downloaded, license-accepted, and pinned at image build time. |
| [`claude-code`](src/claude-code) | Anthropic's Claude Code CLI from the official apt repository, plus the VS Code extension via customizations. |
| [`embedded-rust-tools`](src/embedded-rust-tools) | Cargo crates for embedded Rust work (cargo-binstall, cargo-generate, flip-link, probe-rs-tools); composes after the official rust feature. |

## Usage

```jsonc
"features": {
    "ghcr.io/geoff-coppertop/devcontainer-features/shell-baseline:1": {},
    "ghcr.io/geoff-coppertop/devcontainer-features/connect-iq-sdk:1": {
        "version": "7.4.0"
    },
    "ghcr.io/devcontainers/features/rust:1": {}
}
```

Compose these alongside official `ghcr.io/devcontainers/features/*` features
for language toolchains.

## Prebuilt images

Features are published as install scripts, not image layers, so every
downstream build re-runs them. To skip that, `.github/workflows/prebuild.yml`
bakes the compositions under [`images/`](images) into prebuilt devcontainer
images — one per project family — pushed to
`ghcr.io/geoff-coppertop/devcontainer-images/<name>` (tags: `latest` plus a
`YYYYMMDD` date tag for pinning). They rebuild after every feature release and
weekly (to pick up base-image and upstream-feature updates), for `linux/amd64`.

| Image | Contents |
| --- | --- |
| [`connect-iq`](images/connect-iq) | shell-baseline + claude-code + connect-iq-sdk (SDK pinned at 7.4.0) |
| [`embedded-rust`](images/embedded-rust) | shell-baseline + claude-code + official rust + embedded-rust-tools |
| [`go`](images/go) | shell-baseline + claude-code + official go |

Downstream projects swap their `features` block for the image:

```jsonc
{
    "image": "ghcr.io/geoff-coppertop/devcontainer-images/connect-iq:latest"
}
```

Feature metadata (customizations, remoteUser, etc.) is preserved in the
image's `devcontainer.metadata` label, so behavior matches composing the
features directly. Additional features can still be layered on top via a
`features` block. Projects that need a different Connect IQ SDK version than
the baked-in pin should keep composing the features directly instead.

New GHCR packages default to private — after the first prebuild run, set the
`devcontainer-images/*` packages to public (or authenticate pulls) so
downstream projects can use them.

## Publishing

`.github/workflows/release.yml` runs `devcontainers/action` on every push to
`main` that touches `src/**`, publishing each `src/<name>/` as its own
independently versioned OCI artifact: `ghcr.io/geoff-coppertop/devcontainer-features/<name>:<version>`.

## Testing locally

```bash
devcontainer features test -f shell-baseline -p .
devcontainer features test -f connect-iq-sdk -p .
```
