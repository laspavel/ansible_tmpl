FROM debian:12.6

WORKDIR /app

ARG AGVERSION
ENV AGVERSION=$AGVERSION

RUN apt update -y && apt upgrade -y && \
    apt install -y git dh-dkms build-essential autoconf automake libtool gawk alien fakeroot \
    dkms libblkid-dev uuid-dev libudev-dev libssl-dev zlib1g-dev libaio-dev libattr1-dev \
    libelf-dev linux-headers-generic python3 python3-dev python3-setuptools python3-cffi libcurl4-openssl-dev \
    libffi-dev python3-packaging debhelper-compat dh-python po-debconf python3-all-dev python3-sphinx libpam0g-dev && \
    apt clean && \
    rm -rf /var/lib/apt/lists/*
RUN git clone --branch zfs-$AGVERSION https://github.com/openzfs/zfs.git /usr/src/zfs-$AGVERSION && \
    cd /usr/src/zfs-$AGVERSION && ./autogen.sh && ./configure  && \
    make -j1 native-deb-utils && rm ../openzfs-zfs-dracut_*.deb

CMD ["/bin/bash"]

