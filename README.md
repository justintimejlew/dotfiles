# dotfiles 🐚

My personal shell configuration and terminal customization, managed with [chezmoi](https://www.chezmoi.io/) and [mise](https://mise.jdx.dev/). Primarily used inside dev containers that I run with [Castra](https://github.com/mischavandenburg/castra) on rootless Podman.

## What's Included

- **`.devcontainer/`** – Dockerfile + devcontainer.json, with tools baked into the image for fast container spin-up
- **`.github/`** – GitHub Actions workflow that rebuilds and publishes the image every week, plus Dependabot to keep the pinned actions up to date
- **`setup.sh`** – Castra runs this inside each new container to install chezmoi through mise and apply my dotfiles
- **`.chezmoiscripts/`** – Automated setup scripts run during `chezmoi apply`:
  - `run_once_before_install-packages.sh.tmpl` – installs zsh/tmux/vim/curl + libatomic(1), installs mise, sets zsh as my default shell
  - `run_once_before_selinux-devpod.sh.tmpl` – configures SELinux `container_file_t` context on `~/Documents/GitHub`, on my Fedora hosts only
  - `run_onchange_after_install_packages.sh.tmpl` – trusts and installs mise-managed tools
- **`.chezmoiexternal.toml`** – External resources chezmoi pulls in automatically (mise binary, LazyVim config, tmux plugin manager)
- **`.chezmoi.toml.tmpl`** – Detects local vs. remote (dev container, SSH, Codespaces) environment and adjusts behavior accordingly
- **`dot_zshrc`** – Zsh shell configuration, aliases, environment variables (default shell)
- **`dot_tmux.conf`** – Tmux configuration
- **`dot_config/nvim`** – Neovim config (LazyVim, pulled in via `.chezmoiexternal.toml`)
- **`dot_config/mise/config.toml`** – Tool version management (starship, kubectl, neovim, node, bat, lsd, fzf, lazygit, ripgrep, usage, etc.)
- **`dot_config/starship.toml`** – Starship prompt configuration
- **`local/bin/`** – My personal scripts, symlinked into `PATH`
- **`dot_bashrc`** – Bash shell configuration, aliases, and environment variables
- **`dot_vimrc`** – Vim configuration

## Installation

### Local machine (Fedora / Ubuntu / Debian)

I simply have to run the following command to install chezmoi, my packages, mise, set zsh as default shell, and apply all my dotfiles:
 
```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin" init --apply https://github.com/justintimejlew/dotfiles.git && exec zsh -l
```

If chezmoi is already installed, I can simply run:

```bash
chezmoi init --apply https://github.com/justintimejlew/dotfiles.git && exec zsh -l
```

**NOTE:**
- Confirm local directories are owned by `$USER`.
- `sudo` permission is required to install packages and to change the shell.

### Dev container (Castra)

Castra needs to know where my dotfiles are, so I add this once to `~/.config/castra/config.yaml`:
 
```yaml
dotfiles:
  repo: https://github.com/justintimejlew/dotfiles.git
```
 
Then, from any project that has a `.devcontainer/` folder:
 
```bash
castra up .
castra ssh
```
 
My aliases are `cr` to recreate the container and `cs` to open a shell in it. To pull new dotfiles into a container that already exists I simply run:
 
```bash
chezmoi update # it runs inside containers as well
```
 
**NOTE:** My image ([`dotfiles-devcontainer`](https://github.com/justintimejlew/dotfiles/pkgs/container/dotfiles-devcontainer)) already has zsh, tmux, vim, mise, and all my mise-managed tools, so new containers start quickly. `.chezmoi.toml.tmpl` detects the container and turns off git autoCommit/autoPush there. The SELinux script exits on its own when `semanage` isn't installed.

### Updating

Pull the latest changes from GitHub and reapply:

```bash
chezmoi update
```

### Editing

The best practice is to only edit a dotfile through chezmoi so changes flow back to this repo:

```bash
chezmoi edit ~/.zshrc
chezmoi apply
```
- `chez` is my alias to access the chezmoi files.

Any changes I make, I commit and push from the source directory (which is why I have so many commits, lol):

```bash
git add .
git commit -m "Update zshrc"
git push
```

## Nerd Font Setup (Optional)

I used **[JetBrainsMono Nerd Font](https://www.nerdfonts.com/font-downloads)** because it is recommended for its clean look and extensive glyph coverage.

### macOS

Run the following:

```bash
brew install --cask font-jetbrains-mono-nerd-font
```

Then set the terminal font to **JetBrainsMono Nerd Font** in terminal's preferences.

### Linux (manual install)

Run the following:

```bash
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts

# Download JetBrainsMono Nerd Font
curl -LO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
unzip JetBrainsMono.zip -d JetBrainsMono
rm JetBrainsMono.zip

# Refresh font cache
fc-cache -fv
```

## My Lessons Learned

- **Mise activation order:** `mise activate` must run *before* `starship init` in `dot_zshrc`, or the starship shim won't be on `PATH` yet.
- **SELinux + DevPod:** DevPod workspace directories need the `container_file_t` SELinux context on Fedora hosts, applied via `semanage fcontext` + `restorecon` rather than disabling SELinux outright.
- **Distro-aware scripting:** DevPod containers are Debian/Ubuntu-based even when the host is Fedora — scripts branch on `dnf`/`apt-get` availability rather than assuming one distro.
- **Personalized Docker Image:** Creating my own Dockerfile image via GitHub Actions helps to speed up deployment of my `devpod up` process on new servers maintaining consistent work environment.
- **Moving from DevPod to Castra:** My old image had chezmoi built in, so `setup.sh` failed in containers that only had mise. It now installs chezmoi through mise, so it works in both.
- **Check that an image tag is still updated:** `devcontainers/base:ubuntu-24.04` had not been updated in over a year, while `ubuntu24.04` (no hyphen) was current. Rebuilding every week doesn't help if the base image is stale.
- **Pin GitHub Actions to commit SHAs:** Version tags can be moved to different code, so I pin the full SHA and let Dependabot open the update PRs.
- **Authenticate downloads in CI:** A build failed with an HTTP 403 from GitHub while mise was installing Neovim. I now pass the workflow's `GITHUB_TOKEN` as a build secret, so it is never saved in the image.

> Maintained by [justintimejlew](https://github.com/justintimejlew)
