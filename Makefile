SHELL := /bin/sh

SOLUTION := ElectricTruckOutRun.sln
PROJECT := src/ElectricTruckOutRun.Game/ElectricTruckOutRun.Game.csproj
COMPOSE := docker compose
LOCAL_UID := $(shell id -u)
LOCAL_GID := $(shell id -g)
COMPOSE_ENV := LOCAL_UID=$(LOCAL_UID) LOCAL_GID=$(LOCAL_GID)
RUN := $(COMPOSE_ENV) $(COMPOSE) run --rm --build dev
RUN_PORTS := $(COMPOSE_ENV) $(COMPOSE) run --rm --build --service-ports dev

.DEFAULT_GOAL := help

.PHONY: help build run publish publish-linux publish-windows publish-macos \
	publish-macos-arm64 publish-macos-x64 test clean shell restore watch format \
	format-check docker-build

help:
	@echo "MonoGame Docker development commands:"
	@echo "  make build                 Build the game"
	@echo "  make run                   Run through noVNC on http://localhost:6080"
	@echo "  make watch                 Restart the game when source files change"
	@echo "  make restore               Restore NuGet packages and local tools"
	@echo "  make test                  Run the Core xUnit test project"
	@echo "  make format                Format C# source"
	@echo "  make format-check          Verify C# formatting"
	@echo "  make publish               Publish Linux, Windows, and both macOS builds"
	@echo "  make publish-linux         Publish linux-x64"
	@echo "  make publish-windows       Publish win-x64"
	@echo "  make publish-macos         Publish osx-arm64 and osx-x64"
	@echo "  make shell                 Open a development shell"
	@echo "  make clean                 Remove build and publish output"

docker-build:
	$(COMPOSE_ENV) $(COMPOSE) build

restore:
	$(RUN) sh -lc "dotnet tool restore --tool-manifest src/ElectricTruckOutRun.Game/.config/dotnet-tools.json && dotnet restore $(SOLUTION)"

build:
	$(RUN) dotnet build $(SOLUTION) --configuration Debug

run:
	$(RUN_PORTS) ./scripts/run-game.sh

watch:
	$(RUN_PORTS) ./scripts/run-game.sh dotnet watch --project $(PROJECT) run

test:
	$(RUN) dotnet test $(SOLUTION) --configuration Debug

format:
	$(RUN) dotnet format $(SOLUTION)

format-check:
	$(RUN) dotnet format $(SOLUTION) --verify-no-changes

publish: publish-linux publish-windows publish-macos

publish-linux:
	$(RUN) dotnet publish $(PROJECT) --configuration Release --runtime linux-x64 --self-contained true --output artifacts/publish/linux-x64

publish-windows:
	$(RUN) dotnet publish $(PROJECT) --configuration Release --runtime win-x64 --self-contained true --output artifacts/publish/win-x64

publish-macos: publish-macos-arm64 publish-macos-x64

publish-macos-arm64:
	$(RUN) dotnet publish $(PROJECT) --configuration Release --runtime osx-arm64 --self-contained true --output artifacts/publish/osx-arm64

publish-macos-x64:
	$(RUN) dotnet publish $(PROJECT) --configuration Release --runtime osx-x64 --self-contained true --output artifacts/publish/osx-x64

shell:
	$(RUN) bash

clean:
	$(RUN) dotnet clean $(SOLUTION)
	$(RUN) sh -lc "if [ -d artifacts ]; then find artifacts -mindepth 1 -delete; fi"
