# NOTE: For faster builds, use the split Dockerfile approach:
# - Dockerfile-base: Build once with ./build-base.sh
# - Dockerfile-dev: Use this as the devcontainer dockerfile
# See .devcontainer/README.md for details.
#
# This Dockerfile is kept for reference and single-file builds.
FROM ubuntu:24.04

ARG USERNAME=dev
ARG USER_UID=1001
ARG USER_GID=$USER_UID
ARG ZEPHYR_SDK_VERSION=0.16.8
ARG NRF_CLI_VERSION=10.23.2
ARG CLANGD_VERSION=17.0.3
ARG CROSS_COMPILER_PATH=arm-zephyr-eabi
ARG RENODE_VERSION=1.16.1

# Install basic tools and create user
RUN apt-get update && apt-get install -y wget && rm -rf /var/lib/apt/lists/*

RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    && apt-get update \
    && apt-get install -y sudo \
    && rm -rf /var/lib/apt/lists/* \
    && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME

# Install CMake from Kitware
WORKDIR /tmp
RUN wget https://apt.kitware.com/kitware-archive.sh \
    && bash kitware-archive.sh \
    && rm -rf /var/lib/apt/lists/*

# Install dependencies (Ubuntu 24.04 has Python 3.12 by default)
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash-completion \
    bison \
    bzip2 \
    ccache \
    cmake \
    device-tree-compiler \
    dfu-util \
    file \
    flex \
    gcc \
    git \
    gperf \
    libmagic1 \
    libsdl2-dev \
    make \
    ninja-build \
    openssh-client \
    python3-pip \
    python3-setuptools \
    python3-tk \
    python3-venv \
    python3-wheel \
    udev \
    unzip \
    wget \
    xz-utils \
    zip \
    iputils-ping \
    socat \
    qemu-system \
    libgtk-3-0 \
    libglade2-0 \
    && rm -rf /var/lib/apt/lists/*

# Install Renode (uses mounted cache at /home/dev/.cache/renode)
# Note: Renode only provides amd64 builds. On arm64, this will be skipped.
WORKDIR /tmp
RUN mkdir -p /home/$USERNAME/.cache/renode \
    && ARCH=$(dpkg --print-architecture) \
    && if [ "$ARCH" = "amd64" ]; then \
           RENODE_ARCH="amd64"; \
           if [ -f /home/$USERNAME/.cache/renode/renode_${RENODE_VERSION}_${RENODE_ARCH}.deb ]; then \
               cp /home/$USERNAME/.cache/renode/renode_${RENODE_VERSION}_${RENODE_ARCH}.deb .; \
           else \
               wget https://github.com/renode/renode/releases/download/v${RENODE_VERSION}/renode_${RENODE_VERSION}_${RENODE_ARCH}.deb; \
           fi \
           && dpkg -i renode_${RENODE_VERSION}_${RENODE_ARCH}.deb \
           && mv /opt/renode /usr/local/renode \
           && rm renode_${RENODE_VERSION}_${RENODE_ARCH}.deb \
           && ln -s /usr/local/renode/bin/renode /usr/local/bin/renode; \
       else \
           echo "Skipping Renode: $ARCH architecture not supported (amd64 only)"; \
       fi

# Install clangd (uses mounted cache at /home/dev/.cache/clangd)
WORKDIR /tmp
RUN mkdir -p /home/$USERNAME/.cache/clangd \
    && if [ ! -f /home/$USERNAME/.cache/clangd/clangd-linux-${CLANGD_VERSION}.zip ]; then \
           wget -O /home/$USERNAME/.cache/clangd/clangd-linux-${CLANGD_VERSION}.zip \
               https://github.com/clangd/clangd/releases/download/${CLANGD_VERSION}/clangd-linux-${CLANGD_VERSION}.zip; \
       fi \
    && unzip -o /home/$USERNAME/.cache/clangd/clangd-linux-${CLANGD_VERSION}.zip \
    && mv clangd_${CLANGD_VERSION}/bin/clangd /usr/bin/

# Install west (Zephyr will be initialized on container start)
USER $USERNAME
RUN pip3 install --user --break-system-packages -U west \
    && echo 'export PATH=/home/$USERNAME/.local/bin:"$PATH"' >> /home/$USERNAME/.bashrc
ENV PATH="$PATH:/home/$USERNAME/.local/bin"

# Install Zephyr SDK (uses mounted cache at /home/dev/zephyr-sdk)
USER $USERNAME
WORKDIR /home/$USERNAME/zephyr-sdk
RUN if [ ! -d /home/$USERNAME/zephyr-sdk/zephyr-sdk-${ZEPHYR_SDK_VERSION} ]; then \
        wget -O zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64.tar.xz \
            https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v${ZEPHYR_SDK_VERSION}/zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64.tar.xz \
            && wget -O - https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v${ZEPHYR_SDK_VERSION}/sha256.sum | shasum --check --ignore-missing \
            && tar xvf zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64.tar.xz \
            && rm zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64.tar.xz; \
    fi

USER $USERNAME
WORKDIR /home/$USERNAME/zephyr-sdk/zephyr-sdk-${ZEPHYR_SDK_VERSION}
RUN ./setup.sh -t all -c

# Configure environment
USER $USERNAME
ENV SHELL=bash
ENV ZEPHYR_SDK_INSTALL_DIR=/home/$USERNAME/zephyr-sdk/zephyr-sdk-${ZEPHYR_SDK_VERSION}
ENV PATH=/home/$USERNAME/zephyr-sdk/zephyr-sdk-${ZEPHYR_SDK_VERSION}/${CROSS_COMPILER_PATH}/bin:${PATH}
RUN echo "export ZEPHYR_PROJECT=/home/$USERNAME/zephyrproject" >> /home/$USERNAME/.bashrc \
    && echo "export ZEPHYR_SDK_INSTALL_DIR=/home/$USERNAME/zephyr-sdk/zephyr-sdk-${ZEPHYR_SDK_VERSION}" >> /home/$USERNAME/.bashrc \
    && echo "cd \$ZEPHYR_PROJECT/zephyr" >> /home/$USERNAME/.bashrc
