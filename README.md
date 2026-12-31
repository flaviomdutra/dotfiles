# Development dotfiles

One checkout configures Fish, Neovim, Git, Codex and development tools on **Ubuntu x86_64** (including WSL2) and **Apple Silicon macOS**. The repository lives directly at `~/.config` so applications can read their settings there. Mobile development is optional and runs only on macOS.

[Windows](#windows-with-wsl2) · [macOS](#macos-on-apple-silicon) · [Installation](#installation) · [Command reference](#command-reference) · [Daily workflow](#daily-workflow) · [AWS](#aws-profiles) · [Neovim](#neovim) · [Mobile](#mobile-development) · [Maintenance](#maintenance) · [Troubleshooting](#troubleshooting)

## Manual installation checklist

Choose the host you are setting up. Only the **required** steps are needed for the base installer. The other steps depend on which applications and projects you use.

| Component | Windows with WSL2 | Apple Silicon macOS |
| --- | --- | --- |
| System prerequisites | Install WSL2, Ubuntu and Git inside Ubuntu | Install Apple Command Line Tools |
| Terminal and fonts | Windows Terminal and the Nerd Font on Windows | Ghostty and fonts installed automatically |
| API and database clients | Install Bruno and DBeaver on Windows if needed | Both installed automatically |
| Containers | Optional Docker Desktop with WSL integration | Optional Docker Desktop for Apple Silicon |
| Android and iOS | Mobile commands skip Ubuntu | Full Xcode and one iOS runtime for iOS. Android tooling via the optional mobile installer |

### Windows with WSL2

**Required for a fresh Windows machine**

1. Open PowerShell as Administrator and install [WSL with Ubuntu](https://learn.microsoft.com/en-us/windows/wsl/install). Skip the install command if Ubuntu is already installed.

   ```powershell
   wsl --install -d Ubuntu
   ```

2. Restart Windows if prompted. Launch Ubuntu and create your Linux username and password. Back in PowerShell, update WSL and verify that Ubuntu shows version **2**.

   ```powershell
   wsl --update
   wsl --list --verbose
   ```

   If the version is 1, run `wsl --set-version Ubuntu 2` using the exact distribution name shown in the list.

3. In **Ubuntu**, install the dependencies for cloning and running the installer. Native Ubuntu users can start here.

   ```bash
   sudo apt-get update
   sudo apt-get install -y git curl ca-certificates
   ```

4. Continue to [Installation](#installation) **inside Ubuntu**. Keep the checkout in the Linux home directory. A separate Windows installation of Git, Node.js, Python or Homebrew is unnecessary for this workflow.

**Windows applications and fonts**

- [ ] **[Windows Terminal](https://learn.microsoft.com/en-us/windows/terminal/install)** — install it if missing. Select the Ubuntu profile for development.
- [ ] **[JetBrainsMono Nerd Font](https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip)** — extract the archive and install the regular, bold, italic and bold italic Mono faces on Windows. In Windows Terminal, go to **Settings → Profiles → Ubuntu → Appearance → Font face**, select the installed JetBrainsMono Nerd Font Mono family and save. The installer also installs Linux fonts, which Windows Terminal cannot use directly.
- [ ] **[DBeaver Community](https://dbeaver.io/download/)** — install the Windows edition for remote PostgreSQL connections. Allow the driver download on first connection.
- [ ] **[Bruno](https://www.usebruno.com/downloads)** — install the Windows edition to open API collections.
- [ ] **[Docker Desktop for Windows](https://docs.docker.com/desktop/setup/install/windows-install/)** — only for container workloads. Start Docker Desktop, use the WSL2 engine, then enable Ubuntu under **Settings → Resources → WSL Integration**. Apply the changes. Follow the [Docker WSL guide](https://docs.docker.com/desktop/features/wsl/) if you already have Docker Engine inside Ubuntu.

### macOS on Apple Silicon

**Required for a fresh Mac**

1. Open Terminal and run `uname -m`. Use a native terminal reporting `arm64`.
2. Install Apple's Command Line Tools if missing. Wait for the graphical installer to finish.

   ```bash
   xcode-select --install
   ```

3. Verify the active developer directory and Git, then continue to [Installation](#installation).

   ```bash
   xcode-select -p
   git --version
   ```

The [Brewfile](Brewfile) installs Ghostty, Bruno, DBeaver Community, JetBrains Mono and JetBrainsMono Nerd Font. Skip separate downloads for those apps and fonts.

**Optional Mac installations**

- [ ] **iOS development** — install [Xcode](https://developer.apple.com/xcode/). Launch it, accept the license and complete first launch. In **Xcode → Settings → Components**, install [one iOS Simulator runtime](https://developer.apple.com/documentation/xcode/installing-additional-simulator-runtimes). If no iPhone appears, create one under **Window → Devices and Simulators → Simulators**.
- [ ] **Android development** — use the [mobile commands](#mobile-development) after the base setup. Android Studio is optional. Review the SDK licenses when prompted. The installer handles Watchman, the Android emulator and the ARM64 image.
- [ ] **Containers** — install [Docker Desktop for Apple Silicon](https://docs.docker.com/desktop/setup/install/mac-install/) only if you run containers on the Mac. Skip it when using Windows for Docker.

If you installed Xcode in its standard location, select it and check for an available iPhone before running the iOS setup.

```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
xcodebuild -version
xcrun simctl list devices available
```

## Installation

### 1. Clone and install

Run as your own user. The installer requests elevated privileges for specific system operations. Review the scripts before running them, especially on a machine with existing configuration.

```bash
git clone --branch main https://github.com/flaviomdutra/dotfiles.git ~/.config
```

If this repository is already checked out, skip the clone. If another application has populated `~/.config`, back it up and compare its contents with a temporary clone before merging. The installer checks its location and only runs from a checkout at `~/.config`.

```bash
bash ~/.config/setup.sh
```

The installer prepares system dependencies, installs Homebrew if missing, applies the [Brewfile](Brewfile), builds Bat's theme cache and installs or upgrades global Mise tools. It runs the Herdr installer, configures Git and Codex, restores the Neovim plugin lockfile, installs editor tools and runs checks. Enter your Git author details if prompted.

### 2. Start Fish

Try the installed shell with the command for your platform.

| Platform | Command |
| --- | --- |
| Ubuntu / WSL2 | `/home/linuxbrew/.linuxbrew/bin/fish` |
| Apple Silicon | `/opt/homebrew/bin/fish` |

To make Fish your login shell, run the following command, then sign out and back in.

```bash
bash ~/.config/setup.sh shell
```

On WSL, reopen the Ubuntu profile in Windows Terminal. On macOS, open Ghostty.

### 3. Verify and sign in

```bash
bash ~/.config/setup.sh check
gh auth login
gh auth status
codex login
```

### 4. Finish local configuration

The installer checks command availability. Complete these account and application steps separately on each machine.

- [ ] Authenticate GitHub and Codex using the commands above. For SSH remotes, configure your GitHub SSH key on the machine that runs Git.
- [ ] Configure [AWS profiles](#aws-profiles) and any authorized Kubernetes contexts. Confirm the active account and cluster before use.
- [ ] Recreate database connections in DBeaver and open project collections in Bruno. Keep passwords, certificates and API tokens outside Git.
- [ ] If you installed Docker Desktop, start it and run `docker version` and `docker compose version` in Ubuntu or macOS. Confirm that both client and server appear in the first command.
- [ ] For mobile signing, restore the required certificates, provisioning access and Android keystore from your secure backup before release builds.

## Command reference

Use the full commands below from any directory. Run mobile installation and checks from the trusted mobile project root.

| Command | What it does |
| --- | --- |
| `bash ~/.config/setup.sh` | Same as `install`. |
| `bash ~/.config/setup.sh install` | Prepare the workstation and restore locked Neovim plugins. Rerunning can upgrade packages and runtimes. |
| `bash ~/.config/setup.sh check` | Verify the Codex link, Git identity, Fish commands, Bat theme, Mason receipts and language server executables. |
| `bash ~/.config/setup.sh update` | Repeat package setup, back up the Neovim lockfile, sync plugins and upgrade managed editor tools. |
| `bash ~/.config/setup.sh tools` | Install missing Mason packages and selected Tree-sitter parsers after initial setup. |
| `bash ~/.config/setup.sh shell` | Register Homebrew Fish in `/etc/shells` if needed and run `chsh`. |
| `bash ~/.config/setup.sh git` | Include shared preferences and prompt for missing Git identity fields. |
| `bash ~/.config/setup.sh codex` | Link the shared instructions to `~/.codex/AGENTS.md`. Preserve existing unrelated files. |
| `bash ~/.config/setup.sh aws` | Same as `aws add`. |
| `bash ~/.config/setup.sh aws add` | Configure one or more IAM Identity Center profiles interactively. |
| `bash ~/.config/setup.sh aws list` | List native AWS CLI profiles. |
| `bash ~/.config/setup.sh mobile` | Prepare and check both Android and iOS on Apple Silicon. |
| `bash ~/.config/setup.sh mobile android` | Prepare Android SDK tools and one ARM64 virtual device. |
| `bash ~/.config/setup.sh mobile ios` | Prepare the project's iOS tools and check Xcode and Simulator. |
| `bash ~/.config/setup.sh mobile check` | Run both platform checks and project doctor tasks. |
| `bash ~/.config/setup.sh mobile check android` | Verify the Android emulator, acceleration and project toolchain. |
| `bash ~/.config/setup.sh mobile check ios` | Verify the iPhone simulator and run the iOS doctor. |
| `bash ~/.config/setup.sh mobile start android` | Launch the selected Android virtual device without snapshots. |
| `bash ~/.config/setup.sh mobile start ios` | Boot an available iPhone, preferring one already running, and open Simulator. |

## Daily workflow

### Fish and terminal

Fish adds Homebrew, its PostgreSQL client binaries and `~/.local/bin` to the search path. Interactive shells activate Starship, fzf, Mise, Zoxide and direnv. Use `exec fish` to reload the shell.

| Command or key | Action |
| --- | --- |
| `vim README.md` | Open a file in Neovim. |
| `cat README.md` | View a highlighted file with Bat. |
| `grep TODO src` | Search with ripgrep. Use `command grep` for standard grep behavior. |
| `fd -e ts` | Find TypeScript files. |
| `z backend` / `zi` | Jump to a visited directory or choose interactively. Standard `cd` remains available. |
| `Ctrl+T` / `Ctrl+R` | Search files with a Bat preview or browse command history. |
| `Ctrl+/` | Toggle the preview layout in the configured file picker. |
| `btop` | Inspect processes, CPU and memory. |
| `herdr` | Start the terminal workspace manager. |
| `bat cache --build` | Rebuild the theme cache after editing Bat themes. |

Ghostty uses JetBrainsMono Nerd Font and Catppuccin Mocha. On macOS, use **Cmd+Option+H/J/K/L** to move between splits and **Cmd+Ctrl+H/J/K/L** to resize them left, down, up or right.

Starship keeps the directory, Git state, detected runtimes, command duration and AWS profile on the left. The second line is for input. A red dot marks profiles ending in `-prd`, `-prod` or `-production`. The marker reflects the name only.

### Project runtimes

[Mise](mise/config.toml) tracks the latest global Go, Gradle, Java, Node.js and Python versions. Use each project's pins and lockfiles for reproducible builds. After reviewing the project, run the following commands.

```bash
mise trust
mise install
mise ls
mise tasks ls
```

Use `mise run TASK` for a task listed by the project and `mise exec -- COMMAND` to run a command with its tools. Review any `.envrc` before running `direnv allow`.

Keep pnpm and uv project-local. If a project needs a new pin, replace `VERSION` with the required version and run only the relevant command in that project.

```bash
mise use --pin pnpm@VERSION
mise use --pin uv@VERSION
```

Match pnpm to the project's `packageManager` field. Review the resulting configuration diff before committing.

### Git and Codex

[Shared Git preferences](git/preferences) select Neovim, initialize branches as `main`, prune stale remote references on fetch, set upstream branches on push and allow only fast-forward pulls. Git also uses histogram diffs, zdiff3 conflict markers and recorded conflict resolutions.

| Command | Purpose |
| --- | --- |
| `git config --global --includes --list` | Inspect global settings, including shared preferences. Keep this output private. |
| `git var GIT_AUTHOR_IDENT` | Check the effective commit identity in this directory. |
| `git config --local user.email "you@example.com"` | Override the email in one repository. |
| `lazygit` | Review changes and manage commits interactively. |
| `git worktree add -b feature/example ../feature-example` | Create a separate checkout for parallel work. |
| `git worktree list` | Show active worktrees. |
| `codex` | Start Codex in the current project. The Fish wrapper enables color output. |

The installer preserves an externally managed Codex executable. [Global Codex instructions](codex/AGENTS.md) apply across projects through a symbolic link. [Repository guidelines](AGENTS.md) cover contributions to these dotfiles. Start a new Codex session after changing instructions.

### Infrastructure and databases

| Command | Purpose |
| --- | --- |
| `kubectl config get-contexts` | List configured Kubernetes contexts. |
| `kubectl config current-context` | Verify the selected cluster context. |
| `helm version` | Check the Helm client. |
| `tofu version` | Check the OpenTofu CLI. |
| `jq . file.json` / `yq . file.yaml` | Inspect JSON or YAML. |
| `psql --version` | Check the PostgreSQL client supplied by Homebrew libpq. |

The installer provides clients. Configure cluster access separately. Switching AWS profiles leaves the Kubernetes context unchanged. No local PostgreSQL server is installed. macOS also gets **DBeaver Community** for remote databases and **Bruno** for API requests. Install Windows GUI clients separately.

## AWS profiles

Run `bash ~/.config/setup.sh aws add` once per organization. For example, enter `acme` as the alias and `dev staging prd` as the environments. This creates `acme-dev`, `acme-staging` and `acme-prd`. Existing profiles are skipped.

Enter a common workload region or leave it blank to choose per profile. In the AWS wizard, use the organization's access portal URL and SSO region. Reuse one SSO session name for profiles sharing the same organization. Select the intended account and role for each environment. Edit an existing profile with `aws configure sso --profile acme-dev`.

| Fish command | Action |
| --- | --- |
| `awsenv` | Select a native AWS profile with fzf. |
| `awsenv list` | List profiles without changing the selection. |
| `awsenv acme dev` | Select `acme-dev` by alias and environment. |
| `awsenv acme-dev` | Select a profile by its full name. |
| `awsenv current` | Show the current selection and query the effective caller through STS. |
| `awsenv login` | Refresh the selected direct SSO session. |
| `awsenv off` | Clear the shell's `AWS_PROFILE`. Cached sessions and other credential sources remain available. |

The helper checks the caller before switching. If verification fails for a direct SSO profile, it attempts login and retries. A failed switch leaves the previous profile active. **Verify the account and region before making changes.** Environment credentials can block switching, and region variables can override profile settings.

AWS manages its files under `~/.aws`. On WSL, check whether that directory is shared with Windows before editing it. Keep account details, tokens and credentials outside this repository.

## Neovim

Open a project with `nvim .`. LazyVim provides the editor foundation. Lazy manages plugins, Mason installs editor tools, and Tree-sitter parses source files.

| Area | Tools |
| --- | --- |
| JavaScript, TypeScript, React and TSX | vtsls, ESLint, Prettier and Tailwind CSS |
| Java | JDTLS, Java debug adapter and Java test support |
| Go and Python | gopls, gofumpt, goimports, Pyright and Ruff |
| Configuration and documentation | Lua language server, StyLua, shfmt, JSON, YAML and Marksman |
| Infrastructure | Dockerfile and Compose servers, Hadolint, Terraform language server and TFLint |
| PostgreSQL | SQL parser, pgFormatter and SQLFluff |

### Keybindings

Press keys in sequence in normal mode. The leader key is **Space**.

| Keys | Action |
| --- | --- |
| `;f` / `;r` | Find files or search text under the working directory. |
| `\\` / `;;` | List open buffers or resume the last Telescope picker. |
| `;t` / `;e` | Search help or diagnostics. |
| `;s` / `;c` | Find Tree-sitter symbols or incoming LSP calls. |
| `sf` / `Space f P` | Browse beside the current file or search plugin files. |
| `Space e` / `Space f e` | Toggle NvimTree at the project root. |
| `Space E` / `Space f E` | Toggle NvimTree at the working directory. |
| `h` / `l` inside NvimTree | Close or move to parent / open file or directory. |
| `v` / `s` inside NvimTree | Open in a vertical or horizontal split. |
| `Shift+H` / `Shift+L` | Move to the previous or next buffer. |
| `Alt+Up` / `Alt+Down` | Move lines in normal, insert or visual mode. |
| `Space g d` | Open CodeDiff. |
| `Space c f` | Format the current buffer through Conform. |

For SQL, use a project `.pg_format` to customize formatting. [SQLFluff defaults](sqlfluff/.sqlfluff) select PostgreSQL and leave layout to pgFormatter. Project `.sqlfluff` settings take precedence. Editing requires no database connection.

### Editor commands

| Command inside Neovim | Purpose |
| --- | --- |
| `:Lazy` / `:LazyExtras` | Inspect plugins or manage LazyVim extras. |
| `:Lazy restore` / `:Lazy sync` | Restore locked plugin versions or synchronize plugins. Sync can change the lockfile. |
| `:Mason` / `:MasonLog` | Inspect editor packages or diagnose failed installations. |
| `:TSUpdate` | Update installed parsers. |
| `:ConformInfo` | Inspect formatters for the current file. |
| `:checkhealth` / `:checkhealth vim.lsp` | Run general checks or inspect language servers with a project file open. |
| `:lua vim.diagnostic.open_float()` | Read diagnostics at the cursor. |

## Mobile development

Run these commands **from a trusted mobile project on Apple Silicon**. Ubuntu skips mobile setup. The base installation leaves Xcode, Android Studio, SDK images and simulators out.

1. Review the project's `mise.toml` and tasks before running `mise trust`.
2. For iOS, install and select full Xcode, complete first launch and install one iOS runtime with an available iPhone.
3. For Android, ensure the project defines `android:licenses`, `android:sdk` and `android:doctor`. The iOS check requires `ios:doctor`.
4. Choose the combined workflow below or use the platform-specific commands in the [reference](#command-reference).

```bash
mise trust
bash ~/.config/setup.sh mobile
mise run deps
mise run ios:pods
bash ~/.config/setup.sh mobile check
```

The installer adds Watchman if missing. It requests Node and Yarn from Mise, plus Java and Android SDK tools for Android or Ruby, CocoaPods and CMake for iOS. The project owns version pins and SDK requirements. Review Android licenses interactively. For Android-only development, skip the Pods step.

The default Android SDK path is `~/Library/Android/sdk`. Set `ANDROID_HOME` before entering the project to use another SDK. The installer creates `Pixel_API_36_ARM64` with a Google APIs ARM64 image if missing. Export `ANDROID_AVD_NAME` to reuse an existing compatible device. The emulator runs without snapshots.

**Android** — start the emulator, then run the app in a second terminal in the same project after the device boots.

```bash
bash ~/.config/setup.sh mobile start android
```

```bash
mise run android
```

**iOS** — reuse a running iPhone when available, then launch the app.

```bash
bash ~/.config/setup.sh mobile start ios
mise run ios
```

The `mise run` commands above belong to the mobile project. Use `mise tasks ls` to check the tasks available in another repository.

## Maintenance

### Update an existing machine

```bash
cd ~/.config
git status -uall
git pull --ff-only
bash setup.sh update
git diff -- nvim/lazy-lock.json
```

Review local changes before pulling. The updater does not pull Git changes, upgrade the operating system or update an externally managed Codex installation. It backs up the previous plugin lockfile under `~/.local/state/dotfiles/` before syncing. Review the resulting diff before committing.

### Where to make changes

| Location | Responsibility |
| --- | --- |
| [setup.sh](setup.sh) and [scripts/](scripts/) | Command routing, platform dependencies, Git, AWS, mobile and checks |
| [Brewfile](Brewfile) and [mise/config.toml](mise/config.toml) | Workstation packages and global runtime policy |
| [fish/](fish/) and [starship/](starship/) | Shell aliases, functions, integrations and prompt |
| [ghostty/](ghostty/), [bat/](bat/) and [herdr/](herdr/) | Terminal shortcuts and themes |
| [git/](git/) and [codex/](codex/) | Shared Git preferences and agent instructions |
| [nvim/lua/](nvim/lua/) and [nvim/setup-tools.lua](nvim/setup-tools.lua) | Editor configuration, plugin specs and Mason package checks |
| [sqlfluff/](sqlfluff/) | Shared SQL lint defaults |

### Validate contributions

Run from the repository root after setup.

```bash
bash -n setup.sh
shellcheck -x -P . -S warning setup.sh
fish -n fish/config.fish
fish -n fish/functions/awsenv.fish
fish -n fish/functions/codex.fish
bash setup.sh check
git diff --check
git status -uall
```

Keep changes focused and follow the [contributor guide](AGENTS.md). The root [ignore rules](.gitignore) exclude unrelated configuration directories. Allow new shared paths explicitly. Review individual files before staging, especially in a live home configuration directory.

## Troubleshooting

| Symptom | Next step |
| --- | --- |
| Fish or Homebrew is missing after installation | Start Fish by its absolute path from [installation](#installation), then run `bash ~/.config/setup.sh shell` if desired. |
| Setup stops at an existing Codex file | Back up and merge your local instructions privately. Move the original aside once reviewed, then run `bash ~/.config/setup.sh codex` and resume installation. |
| Git reports an unknown author | Run `bash ~/.config/setup.sh git` interactively. Check the ignored `git/config` and any existing `~/.gitconfig`. |
| No AWS profiles appear | Run `bash ~/.config/setup.sh aws list` and configure any missing profiles with `bash ~/.config/setup.sh aws add`. |
| Missing editor tools | Run `bash ~/.config/setup.sh tools`, then inspect `:MasonLog`. For expired JDTLS snapshots, setup tries Eclipse's current snapshot for that process. |
| Neovim reports no LSP clients | Open a supported source file inside its project before running `:checkhealth vim.lsp`. |
| Terminal graphics warnings | Inline image support depends on the terminal. SQL editing, formatting and language servers work independently of image rendering. |
| Mobile commands skip or fail | Check the host architecture, current project directory, trusted Mise configuration and required tasks. Run the platform-specific mobile check. |
