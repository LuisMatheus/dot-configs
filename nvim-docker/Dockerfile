FROM fedora:latest

RUN dnf install -y --setopt=install_weak_deps=False \
        curl-minimal elixir fd-find gcc gcc-c++ git-core golang gzip lazygit make \
        ncurses-term neovim nodejs npm python3 ripgrep tar tree-sitter-cli unzip \
    && dnf clean all

RUN install -d -m 1777 /nvim-data

ENV HOME=/nvim-home \
    XDG_CONFIG_HOME=/nvim-config \
    EDITOR=nvim \
    VISUAL=nvim

ENTRYPOINT ["nvim"]
