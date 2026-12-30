FROM mcr.microsoft.com/devcontainers/base:ubuntu24.04

# Bake tool packages into my image
RUN apt-get update && apt-get upgrade -y && apt-get install -y tmux vim curl zsh libatomic1 && rm -rf /var/lib/apt/lists/*

# Install mise directly
COPY --from=docker.io/jdxcode/mise /usr/local/bin/mise /usr/local/bin/

# make sure mise is activated in both zsh and bash. Might be overridden by a user's dotfiles.
RUN echo 'eval "$(mise activate bash)"' >> /home/vscode/.bashrc && \
    echo 'eval "$(mise activate zsh)"' >> /home/vscode/.zshrc

# Bake mise-managed tools into my image
USER vscode
COPY --chown=vscode:vscode dot_config/mise/config.toml /home/vscode/.config/mise/config.toml
RUN --mount=type=secret,id=github_token,env=MISE_GITHUB_TOKEN \
    mise trust /home/vscode/.config/mise/config.toml && \
    mise install
RUN git clone https://github.com/tmux-plugins/tpm /home/vscode/.tmux/plugins/tpm
ENV PATH="/home/vscode/.local/share/mise/shims:${PATH}"
USER root
