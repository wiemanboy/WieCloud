FROM golang:1.27.5 AS builder
WORKDIR /app

COPY Image.yaml ./

COPY ./src/go.mod ./src/go.sum ./
RUN go mod download

COPY ./build.sh ./
COPY ./src ./src
RUN ./build.sh


FROM alpine:3.25.0

COPY --from=builder /app/.build /build

ENTRYPOINT ["/build/forgejorunnercontroller"]

