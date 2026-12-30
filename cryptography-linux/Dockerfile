ARG NODE24_ARCH_RELEASE
ARG PYCA_RELEASE
FROM ghcr.io/pyca/static-nodejs-${NODE24_ARCH_RELEASE} AS staticnodejs24
FROM --platform=linux/arm64 busybox:musl AS busybox
FROM quay.io/pypa/${PYCA_RELEASE}
LABEL org.opencontainers.image.authors="Python Cryptographic Authority"
WORKDIR /root
RUN \
  if [ $(uname -m) = "x86_64" ] || [ $(uname -m) = "ppc64le" ] || [ $(uname -m) = "riscv64" ]; \
  then \
    if stat /etc/redhat-release 1>&2 2>/dev/null; then \
      yum -y install binutils perl perl-IPC-Cmd perl-Time-Piece && \
      yum -y clean all && \
      rm -rf /var/cache/yum; \
    fi; \
  fi

# This is done as two separate steps because readelf (binutils) is not available on
# aarch64.
RUN \
  if [ $(uname -m) = "aarch64" ]; \
  then \
    if stat /etc/redhat-release 1>&2 2>/dev/null; then \
      yum -y install perl perl-IPC-Cmd perl-Time-Piece && \
      yum -y clean all && \
      rm -rf /var/cache/yum; \
    fi; \
  fi

RUN --mount=from=busybox,target=/busybox --mount=from=qemu-arm,target=/qemu-arm /qemu-arm/install.sh

COPY --from=staticnodejs24 /out/ /staticnode/24/
ADD install_openssl.sh /root/install_openssl.sh
ADD openssl-version.sh /root/openssl-version.sh
ADD generate_sbom.py /root/generate_sbom.py
RUN ./install_openssl.sh

RUN curl -sSf https://sh.rustup.rs -o /tmp/rustup-init.sh && \
    sh /tmp/rustup-init.sh -y --default-toolchain stable --profile minimal && \
    rm /tmp/rustup-init.sh
ENV PATH="/root/.cargo/bin:$PATH"
