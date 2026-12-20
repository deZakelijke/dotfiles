# Simulates a fresh Ubuntu machine (24.04 by default, override with --build-arg UBUNTU_VERSION=26.04) where only git has been installed.
# Build from the repo root:  docker build -f test/Dockerfile -t dotfiles-test .
ARG UBUNTU_VERSION=24.04
FROM ubuntu:${UBUNTU_VERSION}

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y git sudo \
    && useradd -m -s /bin/bash tester \
    && echo 'tester ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/tester

USER tester
WORKDIR /home/tester
COPY --chown=tester:tester . /home/tester/dotfiles

# First run, from another directory to check the script doesn't depend on $PWD
RUN ./dotfiles/setup.sh --with python
# Second run: must be safe to re-run
RUN ./dotfiles/setup.sh --with python

COPY --chown=tester:tester test/check.sh /home/tester/check.sh
RUN bash -l /home/tester/check.sh
