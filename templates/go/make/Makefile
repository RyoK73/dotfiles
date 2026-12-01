.PHONY: build test check

build:
	go build -o bin/ ./cmd/...

test:
	go test ./... -v

check: build test
	go vet ./...

