#!/bin/bash

# Собирает nginx v1.20.2 на доп.модулями (http_image_filter_module,ngx_brotli,ngx_pagespeed,ngx_http_geoip2_module,ModSecurity-nginx)

wget http://nginx.org/download/nginx-1.20.2.tar.gz
tar zxvf nginx-1.20.2.tar.gz
cd nginx-1.20.2/
apt install build-essential libgd-dev libmaxminddb-dev libtool libssl-dev -y

git clone https://github.com/google/ngx_brotli.git mod_brotli
cd mod_brotli
git submodule update --init
cd ..

git clone https://github.com/pagespeed/ngx_pagespeed.git
./ngx_pagespeed/scripts/build_ngx_pagespeed.sh
cp -r /root/incubator-pagespeed-ngx-latest-stable mod_pagespeed

git clone https://github.com/leev/ngx_http_geoip2_module.git mod_geoip2

git clone https://github.com/SpiderLabs/ModSecurity-nginx.git mod_security
git clone https://github.com/SpiderLabs/ModSecurity
cd ModSecurity
git submodule update --init
./build.sh
./configure
make
make install
cd ..

./configure --prefix=/usr/share --sbin-path=/usr/sbin/nginx --conf-path=/etc/nginx/nginx.conf --modules-path=/usr/share/nginx/modules --error-log-path=/var/log/nginx/error.log --http-log-path=/var/log/nginx/access.log --lock-path=/var/lock/nginx.lock --pid-path=/run/nginx.pid --http-client-body-temp-path=/var/lib/nginx/body --http-fastcgi-temp-path=/var/lib/nginx/fastcgi --http-proxy-temp-path=/var/lib/nginx/proxy --http-scgi-temp-path=/var/lib/nginx/scgi --http-uwsgi-temp-path=/var/lib/nginx/uwsgi --user=nginx --group=nginx --with-file-aio --with-compat --with-http_ssl_module --with-http_realip_module --with-http_sub_module --with-http_dav_module --with-http_gzip_static_module --with-http_stub_status_module --with-http_v2_module --add-dynamic-module=mod_brotli  --add-dynamic-module=mod_pagespeed --add-dynamic-module=mod_security --add-dynamic-module=mod_geoip2 --with-http_image_filter_module
make
make install

nginx -V
