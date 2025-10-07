ARG DEBIAN_VERSION=bookworm
FROM debian:${DEBIAN_VERSION}

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC

# Create a non-root user
ARG USERNAME=devuser
ARG USER_UID=1000
ARG USER_GID=$USER_UID

RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && apt-get update \
    && apt-get install -y sudo \
    && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME

# Install essential build tools and dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    wget \
    git \
    vim \
    nano \
    software-properties-common \
    apt-transport-https \
    gnupg \
    lsb-release \
    pkg-config \
    libssl-dev \
    openssl \
    unzip \
    zip \
    tar \
    gzip \
    procps \
    net-tools \
    iputils-ping \
    dnsutils \
    htop \
    tree \
    jq \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# =============================================================================
# C/C++ Development (for CLion)
# =============================================================================
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    g++ \
    gdb \
    cmake \
    make \
    ninja-build \
    valgrind \
    clang \
    clang-format \
    clang-tidy \
    lldb \
    libc++-dev \
    libc++abi-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# =============================================================================
# Rust Development (for RustRover)
# =============================================================================
USER $USERNAME
ENV RUSTUP_HOME=/home/$USERNAME/.rustup
ENV CARGO_HOME=/home/$USERNAME/.cargo
ENV PATH=$CARGO_HOME/bin:$PATH

RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y \
    && . $CARGO_HOME/env \
    && rustup component add rustfmt clippy rust-analyzer \
    && cargo install cargo-watch cargo-edit

USER root

# =============================================================================
# Go Development (for GoLand)
# =============================================================================
ARG GO_VERSION=1.23.2
ENV GOROOT=/usr/local/go
ENV GOPATH=/home/$USERNAME/go
ENV PATH=$GOROOT/bin:$GOPATH/bin:$PATH

RUN wget -q https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz \
    && tar -C /usr/local -xzf go${GO_VERSION}.linux-amd64.tar.gz \
    && rm go${GO_VERSION}.linux-amd64.tar.gz

USER $USERNAME
RUN mkdir -p $GOPATH/bin
USER root

# =============================================================================
# Ruby Development (for RubyMine)
# =============================================================================
RUN apt-get update && apt-get install -y --no-install-recommends \
    libyaml-dev \
    libffi-dev \
    libreadline-dev \
    zlib1g-dev \
    libgdbm-dev \
    libncurses5-dev \
    libdb-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

USER $USERNAME
ENV RBENV_ROOT=/home/$USERNAME/.rbenv
ENV PATH=$RBENV_ROOT/bin:$RBENV_ROOT/shims:$PATH

RUN git clone https://github.com/rbenv/rbenv.git ~/.rbenv \
    && git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build \
    && echo 'eval "$(rbenv init -)"' >> ~/.bashrc \
    && eval "$(rbenv init -)" \
    && rbenv install 3.1.6 \
    && rbenv global 3.1.6 \
    && gem install bundler rails

USER root

# =============================================================================
# .NET 9 Development (for Rider)
# =============================================================================
RUN wget https://dot.net/v1/dotnet-install.sh -O dotnet-install.sh \
    && chmod +x dotnet-install.sh \
    && ./dotnet-install.sh --channel 9.0 --install-dir /usr/share/dotnet \
    && rm dotnet-install.sh \
    && ln -s /usr/share/dotnet/dotnet /usr/bin/dotnet

ENV DOTNET_ROOT=/usr/share/dotnet
ENV PATH=$PATH:$DOTNET_ROOT:$DOTNET_ROOT/tools

# =============================================================================
# Node.js and Web Development (for WebStorm)
# =============================================================================
ARG NODE_VERSION=20
RUN curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - \
    && apt-get install -y nodejs \
    && npm install -g yarn pnpm typescript ts-node \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# =============================================================================
# Java Development (for IntelliJ IDEA)
# =============================================================================
RUN apt-get update && apt-get install -y --no-install-recommends \
    openjdk-17-jdk \
    maven \
    gradle \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

ENV JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
ENV PATH=$JAVA_HOME/bin:$PATH

# =============================================================================
# Python (useful for various projects)
# =============================================================================
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN ln -s /usr/bin/python3 /usr/bin/python

# =============================================================================
# Database Clients (useful for testing)
# =============================================================================
RUN apt-get update && apt-get install -y --no-install-recommends \
    postgresql-client \
    default-mysql-client \
    sqlite3 \
    redis-tools \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# =============================================================================
# Additional useful tools
# =============================================================================
RUN apt-get update && apt-get install -y --no-install-recommends \
    zsh \
    tmux \
    httpie \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Set up workspace directory
RUN mkdir -p /workspace && chown -R $USERNAME:$USERNAME /workspace

# Set proper permissions
RUN chown -R $USERNAME:$USERNAME /home/$USERNAME

USER $USERNAME
WORKDIR /workspace

# Verify installations
RUN echo "=== Verifying Installations ===" \
    && echo "GCC version:" && gcc --version | head -n1 \
    && echo "G++ version:" && g++ --version | head -n1 \
    && echo "Rust version:" && rustc --version \
    && echo "Cargo version:" && cargo --version \
    && echo "Go version:" && go version \
    && echo "Ruby version:" && ruby --version \
    && echo ".NET version:" && dotnet --version \
    && echo "Node.js version:" && node --version \
    && echo "NPM version:" && npm --version \
    && echo "Java version:" && java -version 2>&1 | head -n1 \
    && echo "Python version:" && python --version

CMD ["/bin/bash"]