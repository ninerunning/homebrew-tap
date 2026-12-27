# ninerunning/tap

Homebrew formulae for [Setstill](https://setstill.com).

```bash
brew tap ninerunning/tap
brew trust ninerunning/tap
brew install ninerunning/tap/setstill
```

The middle line is not optional. Homebrew 7 refuses to load a formula from a
third-party tap until it is trusted, and stops with `Refusing to load formula …
from untrusted tap`. That check belongs to Homebrew and applies to every
non-official tap. Trust is recorded per machine, so it is once per user, not once
per install.

`brew tap` is a `git clone` from github.com; the formula's payload comes from
`https://setstill.com/dl/`. On a network where GitHub is slow, the tarball
instructions at <https://setstill.com/docs/cli> install the same bytes — the same
sha256 proves it.

## What lives here

This is a **single tap for the whole owner**, not one tap per product: every future
CLI goes in `Formula/`, every GUI app goes in `Casks/`, all installable as
`brew install ninerunning/tap/<name>`. A tap is a publishing channel, a formula is
per product — so a new product means a new file, never a new repository.

`Formula/*.rb` (and later `Casks/*.rb`) only. Nothing else, and specifically **no
binaries**.

Binaries are served from `https://setstill.com/dl/` and pinned by sha256 inside each
formula. This repository is cloned by every user who taps it, so committing a
multi-megabyte tarball here would turn a ~30 KB clone into a slow one for everyone,
permanently. `size-guard.yml` fails CI if a large file lands anyway.

## Where the formula comes from

The authoritative copy lives in the product repository at `Formula/setstill.rb`,
next to the code that builds the binary. When a release is cut there:

1. `scripts/package-cli.sh <version>` builds both architectures, writes
   `dist/cli/<version>/SHA256SUMS`, and stages the tarballs for the site deploy.
2. Copy `Formula/setstill.rb` here with the new `version` and both `sha256` values.
3. Commit, tag `v<version>`, and push.

Do not hand-edit a version or hash here without the matching change in the product
repo — a formula that disagrees with the binary is the hardest kind of bug to see.

## Verifying a release

```bash
brew audit --strict --online --formula ninerunning/tap/setstill
brew install ninerunning/tap/setstill
brew test setstill
setstill --version   # setstill 2.0.0 / engine 2.0.0 bundled
```

`--build-from-source` is wrong here and was removed from this list: the formula
ships a prebuilt archive, so there is nothing to build, and the flag only
obscures which URL was actually fetched. `--online` matters because without it
`audit` never checks that the URL resolves — the one failure mode that matters
before a release.

## Versioning

The CLI and its embedded engine share one version line, independent of the Mac
app's App Store version. Both start at 2.x so the major matches the app's. See
<https://setstill.com/docs/cli#version-policy>.

## License

The files in this repository — formulae, README, CI workflow — are MIT licensed
(see `LICENSE`).

The software those formulae install is **not**: the setstill CLI binary is
proprietary. Free of charge to use, without an account, but not open source and
not licensed for redistribution, modification or resale. A `brew install` gives
you the right to run it, nothing more.
