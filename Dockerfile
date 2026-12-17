ARG KUBECTL_TAG=v1.38.0@sha256:7e9c684fa950b451d3e0a1a70f58ed5896873280819abdf83987bddbac65e9c5

### base container image
FROM ubuntu:26.04 AS base

LABEL org.opencontainers.image.authors="dergeberl"
LABEL org.opencontainers.image.source=https://github.com/dergeberl/multitool-container

COPY bash_aliases /root/.bash_aliases
COPY bash_banner /root/.bash_banner

RUN apt-get update && \
      apt-get upgrade -y && \
      apt-get install -y --no-install-recommends  \
      ca-certificates \
      bash \
      curl \
      wget \
      vim \
      nano \
      htop \
      iputils-ping && \
    echo "cat ~/.bash_banner" >> /root/.bashrc && \
    rm -rf /var/lib/apt/lists/* && \
    apt-get clean

CMD ["sleep", "infinity"]


### nettools container image
FROM base AS net

RUN apt-get update && \
      apt-get install -y --no-install-recommends  \
      socat \
      tcpdump \
      dnsutils  \
      nmap \
      net-tools \
      ethtool \
      netcat-openbsd \
      sysstat \
      iftop \
      iotop \
      lsof \
      mtr && \
    rm -rf /var/lib/apt/lists/* && \
    apt-get clean

CMD ["sleep", "infinity"]


### kubectl container image
FROM registry.k8s.io/kubectl:${KUBECTL_TAG} AS kubectl-source

FROM base AS kubectl

COPY --from=kubectl-source /bin/kubectl /usr/local/bin/kubectl

CMD ["sleep", "infinity"]
