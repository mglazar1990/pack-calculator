BINARY=packcalc

.PHONY: build run test docker-build docker-run docker-stop

build:
	go build -o ./bin/$(BINARY) ./cmd/server

run:
	PACK_SIZES=250,500,1000,2000,5000 PORT=8080 go run ./cmd/server

test:
	go test ./... -v

docker-build:
	docker build -t packcalc:latest .

docker-run:
	docker run --rm -p 8080:8080 -e PORT=8080 -e PACK_SIZES=250,500,1000,2000,5000 --name packcalc packcalc:latest

docker-stop:
	-docker stop packcalc