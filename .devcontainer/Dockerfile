FROM ubuntu:22.04

## Setup a user with sudo support
USER root

ARG USERNAME=dev
ARG USER_UID=1001
ARG USER_GID=$USER_UID
ARG ZEPHYR_SDK_VERSION=0.16.8
ARG NRF_CLI_VERSION=10.23.2
ARG SAMPLE_FOLDER_TO_BUILD=samples/basic/blinky
ARG CLANGD_VERSION=17.0.3
ARG CROSS_COMPILER_PATH=arm-zephyr-eabi

RUN apt-get update && apt-get install -y \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Create the user
RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    #
    # [Optional] Add sudo support. Omit if you don't need to install software after connecting.
    && apt-get update \
    && apt-get install -y sudo \
    && rm -rf /var/lib/apt/lists/* \
    && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME

WORKDIR /tmp
RUN wget https://apt.kitware.com/kitware-archive.sh \
    && sudo bash kitware-archive.sh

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
    g++-multilib \
    gcc \
    gcc-multilib \
    git \
    gperf \
    libmagic1 \
    libsdl2-dev \
    make \
    ninja-build \
    openssh-client \
    python3-dev \
    python3-pip \
    python3-setuptools \
    python3-tk \
    python3-wheel \
    udev \
    unzip \
    wget \
    xz-utils \
    zip \
    && rm -rf /var/lib/apt/lists/*

USER $USERNAME
RUN pip3 install --user -U west \
    && echo 'export PATH=/home/$USERNAME/.local/bin:"$PATH"' >> /home/$USERNAME/.bashrc
ENV PATH "$PATH:/home/$USERNAME/.local/bin"

RUN west init /home/$USERNAME/zephyrproject

WORKDIR /home/$USERNAME/zephyrproject
RUN west update \
    && west zephyr-export

RUN pip3 install --user -r /home/$USERNAME/zephyrproject/zephyr/scripts/requirements.txt

WORKDIR /home/$USERNAME
RUN wget https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v${ZEPHYR_SDK_VERSION}/zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64.tar.xz \
    && wget -O - https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v${ZEPHYR_SDK_VERSION}/sha256.sum | shasum --check --ignore-missing \
    && tar xvf zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-x86_64.tar.xz

WORKDIR /home/$USERNAME/zephyr-sdk-${ZEPHYR_SDK_VERSION}
RUN ./setup.sh -t all -c

WORKDIR /home/$USERNAME/zephyrproject/zephyr
RUN west build -p always -b qemu_x86 ${SAMPLE_FOLDER_TO_BUILD}

USER root
WORKDIR /tmp
RUN wget https://nsscprodmedia.blob.core.windows.net/prod/software-and-other-downloads/desktop-software/nrf-command-line-tools/sw/versions-10-x-x/10-23-2/nrf-command-line-tools_${NRF_CLI_VERSION}_amd64.deb \
    && dpkg -i nrf-command-line-tools_${NRF_CLI_VERSION}_amd64.deb \
    && dpkg --unpack /opt/nrf-command-line-tools/share/JLink_Linux_V788j_x86_64.deb \
    && rm -rf /var/lib/dpkg/info/jlink.postinst \
    && dpkg --configure jlink || exit 0

RUN apt-get update \
    && apt install -yf \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /tmp
RUN wget https://github.com/clangd/clangd/releases/download/${CLANGD_VERSION}/clangd-linux-${CLANGD_VERSION}.zip \
    && unzip clangd-linux-${CLANGD_VERSION}.zip \
    && mv clangd_${CLANGD_VERSION}/bin/clangd /usr/bin/

USER $USERNAME
WORKDIR /home/$USERNAME/zephyrproject/zephyr

ENV SHELL=bash
ENV PATH=/home/dev/zephyr-sdk-0.16.4/${CROSS_COMPILER_PATH}/bin:${PATH}
ENV LD_LIBRARY_PATH=/opt/SEGGER/JLink:${LD_LIBRARY_PATH}


# RUN wget https://download.qemu.org/qemu-9.0.0-rc2.tar.xz
# tar xvJf qemu-9.0.0-rc2.tar.xz
# cd qemu-9.0.0-rc2
# ./configure
# make
# RUN west build -t run
