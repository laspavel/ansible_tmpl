FROM oraclelinux:8.10

WORKDIR /app

ARG AGVERSION
ENV AGVERSION=$AGVERSION

RUN dnf update -y && dnf install -y epel-release && \
    dnf install -y binutils elfutils-libelf-devel libtool bison flex perl git dkms gcc make autoconf automake \
        libtool rpm-build kernel-rpm-macros libtirpc-devel libblkid-devel libuuid-devel libudev-devel \
        openssl-devel zlib-devel libaio-devel libattr-devel kernel-devel \ 
        kernel-abi-stablelists python3 python3-devel python3-setuptools \
        python3-cffi libffi-devel ncompress python3-packaging gcc-toolset-11 && \ 
    dnf clean all

RUN git clone --branch zfs-$AGVERSION https://github.com/openzfs/zfs.git /usr/src/zfs-$AGVERSION && \
    cd /usr/src/zfs-$AGVERSION && \
    scl run gcc-toolset-11 "./autogen.sh && ./configure" && \
    make -j1 rpm-utils rpm-dkms

CMD ["/bin/bash"]

