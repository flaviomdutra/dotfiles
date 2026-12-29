# Development dotfiles

Ubuntu x86_64 (including WSL2) and Apple Silicon macOS use the same
checkout at `~/.config`. The root ignore list excludes unrelated application
directories. Review `git status -uall` before staging files.

## First installation

On macOS, run `xcode-select --install` and finish the installer first.
On Ubuntu, install Git, curl and CA certificates first. Run as your own user.
Clone only into an absent or empty directory. If you already have a checkout,
skip the clone. Review and merge any other existing configuration first.

```bash
git clone --branch main https://github.com/flaviomdutra/dotfiles.git ~/.config
bash ~/.config/setup.sh
bash ~/.config/setup.sh check
```

The installer uses sudo for Ubuntu packages and runs the Homebrew and Herdr
installers. It preserves externally managed Codex installations. Fish loads
Homebrew, Mise and direnv. Review each project's .envrc before allowing it.
The global runtime policy lives in mise/config.toml and projects can override it.

## Project package managers

Keep pnpm and uv out of Homebrew and the global Mise config. In a trusted
project with pinned tools, run `mise install` from its root. If a project
needs a new pin, choose the matching command below and replace VERSION
with the version required by the project.

```bash
mise use --pin pnpm@VERSION
mise use --pin uv@VERSION
```

Run only the command the project needs. Keep pnpm consistent with the
`packageManager` field in package.json and preserve the existing lockfile.
Review the project configuration diff before committing.

## Commands

Run `bash ~/.config/setup.sh COMMAND` with one of the following.

| Command | Purpose |
| --- | --- |
| install | Default. Install dependencies, configure Git and Codex, restore the Neovim lockfile and verify tools |
| check | Check Git identity, Codex link, shell commands and Mason tools |
| update | Upgrade managed tools and plugins, backing up lazy-lock.json under ~/.local/state/dotfiles |
| git | Include shared preferences and prompt for missing author details |
| codex | Link the shared instructions into ~/.codex without replacing existing files |
| aws | Add IAM Identity Center profiles or list existing AWS profiles |
| tools | Install missing Mason packages after the initial setup |
| shell | Make Homebrew Fish the login shell |
| mobile | Prepare both mobile toolchains on Apple Silicon from a trusted project root |
| mobile android / mobile ios | Prepare just one platform |
| mobile check | Run both project doctors, or append android or ios to check one |
| mobile start android / mobile start ios | Launch the selected virtual device |

Updates do not pull Git changes or update the OS. Review lockfile changes before publishing.

## Mobile development on Apple Silicon

The base installer skips mobile dependencies. Ubuntu skips all mobile commands.
For iOS, install full Xcode, select it as the active developer directory, complete
first launch and install one iOS runtime with an available iPhone simulator.
Android Studio is optional. The Android command uses the project's SDK tasks,
then creates one Google APIs ARM64 device for API 36. To reuse a different
compatible virtual device, export ANDROID_AVD_NAME before setup and launch.
The emulator runs without Quick Boot snapshots to save space.

After the base setup, open a new Fish shell in the mobile repository. Review
mise.toml before trusting it. The project must provide the relevant tool pins
and tasks (android:licenses, android:sdk, android:doctor and ios:doctor).

```bash
mise trust
bash ~/.config/setup.sh mobile
mise run deps
mise run ios:pods
bash ~/.config/setup.sh mobile check
```

Accept Android licenses interactively. The Android doctor updates the project's
local SDK path. For one platform, append android or ios to mobile and to
mobile check. Skip the Pods step for Android-only development.

Start one device at a time. Keep the Android emulator terminal open and
run the app from another terminal in the same project.

```bash
bash ~/.config/setup.sh mobile start android
mise run android
```

```bash
bash ~/.config/setup.sh mobile start ios
mise run ios
```

## Monitoring, Kubernetes and PostgreSQL

On macOS and Ubuntu (including WSL2), Homebrew installs `btop`, `kubectl`
and `helm`. Fish prefers Homebrew's `kubectl` over Docker Desktop's copy.
Fish also loads the PostgreSQL client tools from Homebrew's `libpq`.
For a Docker database with a published port, connect with
`psql -h localhost -p PORT -U USER -d DATABASE` using your host port.

The Mac Brewfile installs DBeaver Community for remote PostgreSQL connections.
Install DBeaver separately on Windows. Setup does not install a PostgreSQL
server or create a database. Keep connection details outside this repository.

## Private configuration

Git reads the ignored git/config file, which includes git/preferences.
Inspect the combined global settings with `git config --global --includes --list`.
Use repository-local author settings when needed. Pulls require a fast-forward.
The shared Codex instructions are in codex/AGENTS.md. Start a new session
after installation. For parallel changes use separate worktrees, for example
`git worktree add -b feature/example ../feature-example` from a project checkout.

## AWS profiles

Run `bash ~/.config/setup.sh aws add` for each organization. Enter a short
alias, space-separated environments and an optional workload region. For
example, `acme` and `dev staging prd` create three named profiles. Leave
the region blank to choose it separately in each AWS wizard. Select the
correct account and permission set each time. Use a distinct SSO session
name per organization, reusing it for profiles in the same session.
Existing profiles are skipped. To edit one run `aws configure sso --profile NAME`.

The AWS CLI owns all profile data. On WSL check whether ~/.aws is shared
with Windows before editing it. The old ~/.local/share/dotfiles/aws file
is no longer read. No profiles or credentials are stored in this repository.

| Fish command | Action |
| --- | --- |
| `awsenv` | Pick a native profile with fzf |
| `awsenv list` | List native profiles |
| `awsenv acme dev` | Select acme-dev |
| `awsenv personal` | Select an existing profile by its full name |
| `awsenv current` | Show the active selection and query the effective caller |
| `awsenv login` | Refresh the selected direct SSO session |
| `awsenv off` | Clear AWS_PROFILE for this shell |

The selector verifies the caller through STS before switching. For direct
SSO profiles it attempts login if verification fails. Other profiles use
the native credential chain. Use the picker for names matching a command.
Review the displayed account and region before changes. Prompt markers
are based on naming conventions, not permissions. Clearing AWS_PROFILE
does not sign out or disable other sources of credentials.

## Neovim

LazyVim covers JavaScript, TypeScript, React/TSX, Go, Java, Python, Markdown,
JSON, YAML, Docker, Tailwind and Terraform. Use project dependencies for ESLint
rules and framework-specific types. Open a project and run `:checkhealth vim.lsp`.
Mason manages editor tools including Terraform. OpenTofu is available as
`tofu` in the shell. If Eclipse removes Mason's JDTLS snapshot, setup tries
Eclipse's current snapshot for that process. Inspect failures in `:MasonLog`.
LuaRocks integration is disabled. Inline graphics are optional.

### PostgreSQL editing

Open a .sql file in Neovim. Tree-sitter highlights SQL, pgFormatter runs
through Conform (Space c f or normal LazyVim autoformat), and SQLFluff
reports diagnostics. Use a project .pg_format for formatting preferences.
The user config in sqlfluff/.sqlfluff defaults to PostgreSQL and leaves
layout to pgFormatter. Project .sqlfluff settings take precedence.
Use :ConformInfo to inspect formatting and :lua vim.diagnostic.open_float()
to inspect diagnostics. No connection or database server is required.
Run `bash ~/.config/setup.sh tools` on an existing installation.
