# -------- build stage --------
FROM golang:1.25 AS build

# Set the working directory inside the container
WORKDIR /app
COPY go.mod ./
RUN go mod download
COPY . .

# Build binary for Linux AMD64 (since distroless runs on amd64)
# Disable VCS stamping to avoid Git errors
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -buildvcs=false -o /bin/packcalc ./cmd/server

# -------- runtime stage --------
FROM gcr.io/distroless/base-debian12:nonroot

# Security best practice: run as non-root user
USER nonroot:nonroot

WORKDIR /
COPY --from=build /bin/packcalc /packcalc
COPY --from=build /app/web /web

# Set default environment variables
ENV PORT=8080
ENV PACK_SIZES=250,500,1000,2000,5000

EXPOSE 8080
ENTRYPOINT ["/packcalc"]