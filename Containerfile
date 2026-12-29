FROM alpine:3.25 as builder
RUN apk add \
    curl-dev \
    gcc \
    git \
    libc-dev \
    libconfig-dev \
    libmicrohttpd-dev \
    libucontext-dev \
    meson \
    ninja \
    openssl-dev \
    sqlite-dev

WORKDIR /root
COPY . /root
RUN meson setup --prefix=/usr -Dtest=false -Ddefault_library=static build && \
    meson compile -j ${JOBS:-$(nproc)} -C build && \
    mkdir /install && \
    DESTDIR=/install meson install --no-rebuild -C build --skip-subproject

FROM alpine:3.25
LABEL org.opencontainers.image.authors="Stephen Brennan <stephen@brennan.io>"
RUN apk add \
    curl \
    gcompat \
    libconfig \
    libcurl \
    libmicrohttpd \
    libucontext \
    msmtp \
    openssl \
    perl \
    sqlite-libs \
    tzdata
COPY --from=builder /install/ /
RUN adduser --disabled-password cbot
USER cbot
ENTRYPOINT ["/usr/bin/cbot"]
