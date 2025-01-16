FROM oraclelinux:9

WORKDIR /app

ARG AGVERSION
ENV AGVERSION=$AGVERSION

RUN dnf update -y && dnf install -y epel-release && \
    dnf config-manager --set-enabled ol9_codeready_builder && dnf makecache && \
    dnf install -y gcc make autoconf git automake libtool rpm-build kernel-rpm-macros \
        libblkid-devel libuuid-devel libudev-devel openssl-devel zlib-devel libaio-devel \
        libtirpc-devel libattr-devel elfutils-libelf-devel kernel-devel kernel-abi-stablelists python3 python3-devel \
        python3-setuptools python3-cffi libffi-devel && \
    dnf install -y python3-packaging dkms && \
    dnf clean all

RUN git clone --branch zfs-$AGVERSION https://github.com/openzfs/zfs.git /usr/src/zfs-$AGVERSION && \
    cd /usr/src/zfs-$AGVERSION && ./autogen.sh && ./configure && \
    make -j1 rpm-utils rpm-dkms

CMD ["/bin/bash"]

