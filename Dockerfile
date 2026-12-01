# builder 编译阶段
FROM alpine:3.19 AS builder

RUN apk add --no-cache \
    build-base readline-dev openssl-dev ncurses-dev git cmake zlib-dev libsodium-dev gnu-libiconv

ENV LD_PRELOAD=/usr/lib/preloadable_libiconv.so
ENV USE_MUSL=YES

WORKDIR /src
COPY . /src
RUN git submodule init && git submodule update
RUN ./configure && make -j$(nproc)

# 运行阶段
FROM alpine:3.19

RUN apk add --no-cache readline openssl libsodium gnu-libiconv
ENV LD_PRELOAD=/usr/lib/preloadable_libiconv.so

WORKDIR /usr/vpnserver
COPY --from=builder /src/build/vpnserver/vpnserver ./vpnserver
COPY --from=builder /src/build/vpncmd/vpncmd ./vpncmd

# 端口说明
# 5555/tcp 管理端口；500/udp、4500/udp、1701/tcp L2TP/IPsec；1194 OpenVPN
EXPOSE 5555/tcp 500/udp 4500/udp 1701/tcp 1194/udp

# 持久化配置
VOLUME ["/usr/vpnserver"]

# 启动
CMD ["./vpnserver", "start", "-foreground"]
