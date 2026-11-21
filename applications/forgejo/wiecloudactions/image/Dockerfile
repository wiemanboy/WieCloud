FROM kcllang/kcl:v0.13.3 AS kcl

FROM alpine:3.24.4

RUN apk update && apk add --no-cache \
    bash \
    jq \
    yq \
    git \
    curl \
    wget \
    docker-cli \
    helm \
    nodejs

# Install kcl an dependencies
COPY --from=kcl /lib64/ld-linux-x86-64.so.2 /lib64/ld-linux-x86-64.so.2
COPY --from=kcl /lib/x86_64-linux-gnu/libc.so.6 /lib/x86_64-linux-gnu/libc.so.6
COPY --from=kcl /lib/x86_64-linux-gnu/libm.so.6 /lib/x86_64-linux-gnu/libm.so.6
COPY --from=kcl /lib/x86_64-linux-gnu/libdl.so.2 /lib/x86_64-linux-gnu/libdl.so.2
COPY --from=kcl /lib/x86_64-linux-gnu/libpthread.so.0 /lib/x86_64-linux-gnu/libpthread.so.0
COPY --from=kcl /lib/x86_64-linux-gnu/librt.so.1 /lib/x86_64-linux-gnu/librt.so.1
COPY --from=kcl /lib/x86_64-linux-gnu/libgcc_s.so.1 /lib/x86_64-linux-gnu/libgcc_s.so.1
COPY --from=kcl /usr/local/bin/kcl /usr/local/bin/kcl

ENTRYPOINT ["/bin/bash"]
