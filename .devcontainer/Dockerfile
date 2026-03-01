FROM node:20

ARG TZ
ENV TZ="$TZ"

ARG GODOT_VERSION_TAG=4.6-stable
ARG GODOT_TEMPLATES_DIR=4.6.stable
# Godot headless export で必要になりがちな最低限の依存（念のため）
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl unzip \
    libasound2 libpulse0 \
    libx11-6 libxrandr2 libxi6 \
    libgl1 \
  && rm -rf /var/lib/apt/lists/*

# Install basic development tools and iptables/ipset
RUN apt update && apt install -y less \
  git \
  procps \
  sudo \
  fzf \
  zsh \
  man-db \
  unzip \
  gnupg2 \
  gh \
  iptables \
  ipset \
  iproute2 \
  dnsutils \
  aggregate \
  jq

# Ensure default node user has access to /usr/local/share
RUN mkdir -p /usr/local/share/npm-global && \
  chown -R node:node /usr/local/share

ARG USERNAME=node

# Persist bash history.
RUN SNIPPET="export PROMPT_COMMAND='history -a' && export HISTFILE=/commandhistory/.bash_history" \
  && mkdir /commandhistory \
  && touch /commandhistory/.bash_history \
  && chown -R $USERNAME /commandhistory

# Set `DEVCONTAINER` environment variable to help with orientation
ENV DEVCONTAINER=true

# Create workspace and config directories and set permissions
RUN mkdir -p /workspace /home/node/.claude && \
  chown -R node:node /workspace /home/node/.claude

WORKDIR /workspace

RUN ARCH=$(dpkg --print-architecture) && \
  wget "https://github.com/dandavison/delta/releases/download/0.18.2/git-delta_0.18.2_${ARCH}.deb" && \
  sudo dpkg -i "git-delta_0.18.2_${ARCH}.deb" && \
  rm "git-delta_0.18.2_${ARCH}.deb"

# Set up non-root user
USER node

# Install global packages
ENV NPM_CONFIG_PREFIX=/usr/local/share/npm-global
ENV PATH=$PATH:/usr/local/share/npm-global/bin

# Set the default shell to zsh rather than sh
ENV SHELL=/bin/zsh

# Default powerline10k theme
RUN sh -c "$(wget -O- https://github.com/deluan/zsh-in-docker/releases/download/v1.2.0/zsh-in-docker.sh)" -- \
  -p git \
  -p fzf \
  -a "source /usr/share/doc/fzf/examples/key-bindings.zsh" \
  -a "source /usr/share/doc/fzf/examples/completion.zsh" \
  -a "export PROMPT_COMMAND='history -a' && export HISTFILE=/commandhistory/.bash_history" \
  -x

# Install Claude
#RUN npm install -g @anthropic-ai/claude-code
RUN curl -fsSL https://claude.ai/install.sh -o /tmp/install.sh \
    && bash /tmp/install.sh \
    && rm /tmp/install.sh
    && echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
    && source ~/.zshrc

# Copy and set up firewall script
COPY init-firewall.sh /usr/local/bin/
USER root
RUN chmod +x /usr/local/bin/init-firewall.sh && \
  echo "node ALL=(root) NOPASSWD: /usr/local/bin/init-firewall.sh" > /etc/sudoers.d/node-firewall && \
  chmod 0440 /etc/sudoers.d/node-firewall
USER node

# --- Godot binary ---
USER root
RUN mkdir -p /opt/godot && \
    curl -L -o /tmp/godot.zip \
      "https://godot-releases.nbg1.your-objectstorage.com/${GODOT_VERSION_TAG}/Godot_v${GODOT_VERSION_TAG}_linux.x86_64.zip" && \
    unzip /tmp/godot.zip -d /opt/godot && \
    rm /tmp/godot.zip && \
    ln -s /opt/godot/Godot_v${GODOT_VERSION_TAG}_linux.x86_64 /usr/local/bin/godot && \
    chmod +x /usr/local/bin/godot

# --- Export templates (tpz) ---
# Godot は export templates を ~/.local/share/godot/export_templates/<version>/ に探しにいくのが一般的です。 :contentReference[oaicite:4]{index=4}
RUN mkdir -p /opt/godot-templates && \
    curl -L -o /tmp/templates.tpz \
      "https://godot-releases.nbg1.your-objectstorage.com/${GODOT_VERSION_TAG}/Godot_v${GODOT_VERSION_TAG}_export_templates.tpz" && \
    unzip /tmp/templates.tpz -d /opt/godot-templates && \
    rm /tmp/templates.tpz && \
    chmod -R a+rX /opt/godot-templates
ENV GODOT_EXPORT_TEMPLATES_PATH=/opt/godot-templates/templates/${GODOT_TEMPLATES_DIR}
USER node