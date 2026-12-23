ARG GO_VERSION=1.27.5
ARG PKG="my_mcp"
ARG USR="https://github.com/J-Siu"
ARG VER=v1.1.4

FROM golang:${GO_VERSION}-alpine AS build_base
ARG USR
ARG VER

RUN apk add --no-cache git

WORKDIR /src
RUN git clone --depth 1 --branch "${VER}" ${USR}/go-my-mcp.git . \
&& CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/go-my-mcp .

FROM alpine:edge
ARG PKG
ARG USR
ARG VER
LABEL version=${VER}
LABEL maintainers="[John Sing Dao Siu](${USR})"
LABEL name="${PKG}"
LABEL usage="${USR}/docker_my_mcp/blob/master/README.md"
LABEL description="Docker - My MCP (SearXNG and Web Fetch)"
RUN apk add --no-cache ca-certificates \
&& addgroup -S app \
&& adduser -S -G app -h /home/app app \
&& mkdir -p /home/app \
&& chown app:app /home/app

WORKDIR /home/app
ENV HOME=/home/app

COPY --from=build_base --chown=app:app /out/go-my-mcp /usr/local/bin/go-my-mcp

USER app:app
EXPOSE 9000
ENTRYPOINT ["go-my-mcp"]

# cspell:words addgroup adduser
