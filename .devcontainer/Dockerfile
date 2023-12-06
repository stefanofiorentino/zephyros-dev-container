FROM ubuntu:latest

## Setup a user with sudo support
USER root

ARG USERNAME=dev
ARG USER_UID=1001
ARG USER_GID=$USER_UID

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
RUN apt-get update && apt-get install -y --no-install-recommends git cmake ninja-build gperf \
  ccache dfu-util device-tree-compiler wget \
  python3-dev python3-pip python3-setuptools python3-tk python3-wheel xz-utils file \
  make gcc gcc-multilib g++-multilib libsdl2-dev libmagic1 \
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
RUN wget https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v0.16.4/zephyr-sdk-0.16.4_linux-x86_64.tar.xz \
    && wget -O - https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v0.16.4/sha256.sum | shasum --check --ignore-missing \
    && tar xvf zephyr-sdk-0.16.4_linux-x86_64.tar.xz

WORKDIR /home/$USERNAME/zephyr-sdk-0.16.4
RUN ./setup.sh -t all -c

WORKDIR /home/$USERNAME/zephyrproject/zephyr
RUN west build -p always -b ubx_evkninab4_nrf52833 samples/basic/blinky
