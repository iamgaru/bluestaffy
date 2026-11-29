# Blue Staffy mod — convenience targets
# Usage: make <target>

# Minecraft 26.x needs Java 25 to build; prefer a system JDK 25, else the one in Gradle's JDK folder
JAVA_HOME ?= $(shell /usr/libexec/java_home -F -v 25 2>/dev/null || echo $(HOME)/.gradle/jdks/temurin-25/Contents/Home)
export JAVA_HOME

# Remote Minecraft game dir for `make deploy` (an ~/.ssh/config alias works; key auth required)
DEPLOY_HOST ?= minemac
DEPLOY_MC_DIR ?= Library/Application Support/minecraft
# Worlds (save folder names, comma-separated) that `make deploy-packs` adds the data pack to
DEPLOY_WORLDS ?= Schmody
export DEPLOY_HOST DEPLOY_MC_DIR DEPLOY_WORLDS

.PHONY: build build-fabric build-neoforge run-fabric run-neoforge clean jar-fabric jar-neoforge deploy deploy-setup packs demo-world deploy-packs help

help:
	@echo "Targets:"
	@echo "  make build            — compile and package both Fabric and NeoForge JARs"
	@echo "  make build-fabric     — Fabric JAR only"
	@echo "  make build-neoforge   — NeoForge JAR only"
	@echo "  make run-fabric       — launch Fabric client for in-game testing"
	@echo "  make run-neoforge     — launch NeoForge client for in-game testing"
	@echo "  make clean            — delete build artefacts"
	@echo "  make jar-fabric       — build and print the Fabric JAR path"
	@echo "  make jar-neoforge     — build and print the NeoForge JAR path"
	@echo "  make deploy           — build Fabric JAR and copy it + Fabric API + Architectury to DEPLOY_HOST"
	@echo "  make deploy-setup     — one-time: install a Fabric Loader profile into DEPLOY_HOST's Minecraft Launcher"
	@echo ""
	@echo "Vanilla edition (no mod loader):"
	@echo "  make packs            — build the data pack and resource pack zips into build/packs/"
	@echo "  make demo-world       — build a ready-to-play demo world zip (packs embedded)"
	@echo "  make deploy-packs     — install packs + demo world on DEPLOY_HOST, data pack into DEPLOY_WORLDS"

build:
	./gradlew :fabric:build :neoforge:build

build-fabric:
	./gradlew :fabric:build

build-neoforge:
	./gradlew :neoforge:build

run-fabric:
	./gradlew :fabric:runClient

run-neoforge:
	./gradlew :neoforge:runClient

clean:
	./gradlew clean

jar-fabric: build-fabric
	@ls fabric/build/libs/*.jar | grep -v -- -raw

jar-neoforge: build-neoforge
	@ls neoforge/build/libs/*.jar | grep -v -- -raw

deploy: build-fabric
	scripts/deploy.sh mods

deploy-setup:
	scripts/deploy.sh setup

packs:
	scripts/build_packs.sh

demo-world:
	scripts/make_demo_world.sh

deploy-packs: demo-world
	scripts/deploy.sh packs
