# PebbleOS build environment — Ubuntu 24.04 on aarch64 (Apple M-series host)
#
# Build:  podman build -t pebbleos-builder .
# Run:    podman run --rm -it -v "$(pwd)":/src:z pebbleos-builder
#
# On first run the entrypoint creates the Python venv and installs dependencies
# automatically. Subsequent runs reuse the venv from the bind-mounted source tree.

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# System packages (matches docs/development/getting_started.md Ubuntu 24.04 list)
# gcc-multilib is omitted: on aarch64 it targets 32-bit ARM, not needed for arm-none-eabi builds.
RUN apt-get update && apt-get install -y --no-install-recommends \
    bison \
    ca-certificates \
    clang \
    cmake \
    curl \
    flex \
    gcc \
    gettext \
    git \
    gperf \
    lcov \
    libfreetype-dev \
    libglib2.0-dev \
    libgtk-3-dev \
    libncurses-dev \
    librsvg2-bin \
    llvm \
    make \
    nodejs \
    npm \
    openocd \
    pkg-config \
    python3-dev \
    python3-venv \
    wget \
    xz-utils \
    && rm -rf /var/lib/apt/lists/*

# ARM GNU Toolchain 14.2.Rel1 (aarch64-hosted, arm-none-eabi target)
RUN wget -q \
    "https://developer.arm.com/-/media/Files/downloads/gnu/14.2.rel1/binrel/arm-gnu-toolchain-14.2.rel1-aarch64-arm-none-eabi.tar.xz" \
    -O /tmp/arm-toolchain.tar.xz \
    && tar -xf /tmp/arm-toolchain.tar.xz -C /opt \
    && rm /tmp/arm-toolchain.tar.xz

ENV PATH="/opt/arm-gnu-toolchain-14.2.rel1-aarch64-arm-none-eabi/bin:${PATH}"

# Emscripten SDK 4.0.7
RUN git clone --depth 1 https://github.com/emscripten-core/emsdk.git /opt/emsdk \
    && /opt/emsdk/emsdk install 4.0.7 \
    && /opt/emsdk/emsdk activate 4.0.7

ENV EMSDK=/opt/emsdk \
    EM_CONFIG=/opt/emsdk/.emscripten \
    PATH="/opt/emsdk:/opt/emsdk/upstream/emscripten:${PATH}"

# Entrypoint: auto-creates the Python venv on first run and activates it
COPY container/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Auto-activate the venv in interactive bash sessions
RUN echo 'if [ -f /src/.venv/bin/activate ]; then source /src/.venv/bin/activate; fi' \
    >> /root/.bashrc

WORKDIR /src

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["bash"]
