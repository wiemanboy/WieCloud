FROM itzg/rcon-cli:1.10.0 AS rcon

FROM alpine:3.25.0 AS alpine

COPY --from=rcon /rcon-cli /bin/rcon-cli

ENTRYPOINT ["/bin/rcon-cli"]
