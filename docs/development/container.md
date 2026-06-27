# Container build environment

If you prefer not to install dependencies directly on your host, you can build
PebbleOS inside a [Podman](https://podman.io/) container running Ubuntu 24.04.
The container image bundles the ARM GNU toolchain and Emscripten; on first run
it automatically creates the Python virtual environment and installs Python
dependencies from `requirements.txt`.

These instructions target Apple Silicon (M-series) Macs but the same
`Containerfile` works on any aarch64 Linux host.

## Prerequisites

Install Podman:

```shell
brew install podman
podman machine init
podman machine start
```

## Build the image

From the root of the PebbleOS repository:

```shell
podman build -t pebbleos-builder .
```

This downloads the ARM GNU toolchain (~250 MB) and Emscripten SDK (~1 GB), so
the first build takes a while. Subsequent builds are fast thanks to layer caching.

## Run the container

Mount the repository into the container and open an interactive shell:

```shell
podman run --rm -it -v "$(pwd)":/src:z pebbleos-builder
```

On first run the entrypoint automatically:

1. Creates a Python virtual environment at `.venv` inside your repository.
2. Runs `pip install -r requirements.txt`.

These files live in your bind-mounted source tree, so they persist between
container runs and are reused on every subsequent start.

## Build the firmware

Once inside the container, configure and build. For the **Pebble Time 2**:

```shell
./pbl configure --board obelix@pvt --slot 1
./pbl build
```

`--slot 1` targets the inactive firmware slot, which is required for Bluetooth
sideloading onto a factory-fresh watch (see {doc}`building_fw` for details on
slot selection). To then create a sideloadable bundle:

```shell
./waf bundle
```

See {doc}`options` for all available board names and build flags.

## Non-interactive use

You can pass a command directly to skip the interactive shell:

```shell
podman run --rm -v "$(pwd)":/src:z pebbleos-builder ./pbl build
```

## Updating Python dependencies

If `requirements.txt` changes (e.g. after a `git pull`), re-run pip inside the
container:

```shell
pip install -r requirements.txt
```

The venv is in your source tree, so this persists without rebuilding the image.
