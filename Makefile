VGO=go
GOBIN := $(shell $(VGO) env GOPATH)/bin
LINT := $(GOBIN)/golangci-lint

# The prover is pure Go: it must build with CGO disabled
export CGO_ENABLED=0

all: test go-mod-tidy
test: lint
		$(VGO) test ./... -cover -coverprofile=coverage.txt -covermode=atomic -timeout=120s ${TEST_ARGS}
coverage.html:
		$(VGO) tool cover -html=coverage.txt
coverage: test coverage.html
lint: ${LINT}
		GOGC=20 $(LINT) run -v --timeout 5m
${LINT}:
		$(VGO) install github.com/golangci/golangci-lint/cmd/golangci-lint@v1.64.8
go-mod-tidy: .ALWAYS
		$(VGO) mod tidy
.ALWAYS: ;
clean:
		$(VGO) clean
		rm -f coverage.txt
