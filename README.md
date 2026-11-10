<a id="readme-top"></a>
<div align="center">
<a href="https://github.com/dlang-supplemental/repo-get/graphs/contributors"><img src="https://img.shields.io/github/contributors/dlang-supplemental/repo-get.svg?style=for-the-badge" alt="Contributors"></a>
<a href="https://github.com/dlang-supplemental/repo-get/network/members"><img src="https://img.shields.io/github/forks/dlang-supplemental/repo-get.svg?style=for-the-badge" alt="Forks"></a>
<a href="https://github.com/dlang-supplemental/repo-get/stargazers"><img src="https://img.shields.io/github/stars/dlang-supplemental/repo-get.svg?style=for-the-badge" alt="Stars"></a>
<a href="https://github.com/dlang-supplemental/repo-get/issues"><img src="https://img.shields.io/github/issues/dlang-supplemental/repo-get.svg?style=for-the-badge" alt="Issues"></a>
<br />
<h3 align="center">repo-get</h3>
<p align="center">
Multi-VCS repository fetch library for D — SDL profiles for git, svn, hg, fossil, and more.<br />
<a href="https://dlang-supplemental.github.io/repo-get/"><strong>Explore the docs</strong></a><br /><br /><a href="https://github.com/dlang-supplemental/repo-get/releases">Releases</a>
&middot;
<a href="https://github.com/dlang-supplemental/repo-get/issues">Report Bug</a>
</p>
</div>


## About The Project

`repo-get` picks a version-control backend from URL patterns and runs clone, pull, and status using declarative https://sdlang.org/[SDL] profiles.
Default definitions live in `vcs-profiles.sdl`; an optional user cache under `~/.dlang-supplemental/repo-get/` can overlay or refresh profiles from this repo's `main` branch.

### Features

* SDL-defined VCS profiles (git, Subversion, Mercurial, Jujutsu, Darcs, Fossil, Bazaar, CVS, Perforce-style URLs in the bundled set)
* `VCSProvider` interface: clone, pull, status, availability checks
* Thin forge metadata profiles (`forge-profiles.sdl` / `getForge`) — host URL patterns and label only; sync engines stay in consumers (for example issues-browser)
* Bootstrap HTTP downloads resolved through https://github.com/AMDphreak/libequivalence[libequivalence] rules in `bootstrap.sdl`
* Platform facts (`repoget.platform`) for matcher rules on Windows, Linux, and macOS

### Scope (keep it thin)

`repo-get` is a **library** for VCS fetch + declarative profiles. It is fine to host forge *schema* next to VCS profiles so CI and apps share one package.

Do **not** put forge API clients, SQLite archives, or daemon IPC here — that overloads the library and slows CI. Prefer a consumer project for sync/browse.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Installation

* A https://dlang.org/download.html[D compiler] and https://github.com/dlang/dub[DUB]

Add the package to your `dub.json` or `dub.sdl` (path, Git URL, or https://code.dlang.org[DUB registry] name), then import `repoget` and `repoget.platform`.

Tagged releases publish static libraries for Linux/Windows/macOS (x86_64 and arm64 where runners exist). Prefer `dub` dependency resolution over downloading `.a`/`.lib` by hand unless you are embedding outside DUB.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

Primary entry points:

* `getProvider(string url)` — resolve a `VCSProvider` from a URL
* `getManager()` / `ProfileManager` — load profiles, optional remote refresh
* `getForge(string hostOrUrl)` / `ForgeProfileManager` — resolve forge metadata profiles (`forge-profiles.sdl`) for issues/PRs/discussions CLI templates (consumed by tools such as https://github.com/dev-centr/issues-browser[issues-browser]; this library does not run the sync engine)
* `BootstrapDownloader.download` — fetch a file using curl, wget, or PowerShell per bootstrap rules

### Configuration

Bundled profiles are compiled in via `stringImportPaths`.
To refresh from GitHub, call `ProfileManager.updateFromRemote()` (writes under `~/.dlang-supplemental/repo-get/`).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

https://opensource.org/licenses/BSL-1.0[Boost Software License 1.0] (BSL-1.0)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Changelog

See [CHANGELOG.adoc](CHANGELOG.adoc). Summary notes also ship with https://github.com/dlang-supplemental/repo-get/releases[GitHub Releases].

## Contact

DLang Supplemental — dlang@devcentr.org

* Project: https://github.com/dlang-supplemental/repo-get
* Site: https://dlang-supplemental.github.io

<p align="right">(<a href="#readme-top">back to top</a>)</p>
