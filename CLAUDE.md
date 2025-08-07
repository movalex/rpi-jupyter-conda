# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a modern Jupyter Lab container project optimized for Raspberry Pi with Python 3.11. The project provides both legacy (BerryConda-based) and modern (pip-based) versions of a scientific computing environment for ARM devices.

## Build Commands

### Build the Docker image
```bash
# Build with default settings (uses Dockerfile, not Dockerfile.modern referenced in docs)
./build.sh

# Build with custom parameters
./build.sh <image_name> <tag> <dockerfile>

# Manual build (single platform)
docker build -t rpi-jupyter-modern:latest .

# Multi-platform build (requires buildx)
docker buildx build --platform linux/arm64,linux/arm/v7 --tag rpi-jupyter-modern:latest .
```

### Run the container
```bash
# Run with default settings
./run.sh

# Run with custom parameters  
./run.sh <image_name> <container_name> <host_port> <work_directory>

# Using Docker Compose
docker-compose up -d

# Using Docker Compose with HTTPS proxy
docker-compose --profile with-proxy up -d
```

## Architecture

### Key Components

- **Dockerfile**: Main container definition using Python 3.11 slim base image
- **docker-compose.yml**: Orchestration file with optional nginx reverse proxy
- **build.sh**: Multi-platform build script with buildx support
- **run.sh**: Modern container runner with proper volume mounting
- **pi_run_conda.sh**: Legacy runner script

### Container Architecture

- **Base Image**: `python:3.11-slim-bullseye`
- **User**: `jovyan` (UID 1000, GID 100) - non-root for security
- **Working Directory**: `/home/jovyan/work`
- **Port**: 8888 (JupyterLab)
- **Health Check**: HTTP GET on `/api` endpoint every 30s

### Volume Mounts

Standard volume configuration:
- `./work:/home/jovyan/work` - Persistent notebook storage
- `/etc/localtime:/etc/localtime:ro` - Timezone synchronization

### Scientific Stack

Pre-installed packages include:
- JupyterLab 4.0.x, NumPy 1.24.x, Pandas 2.0.x
- Matplotlib 3.7.x, Seaborn 0.12.x, SciPy 1.11.x  
- Scikit-learn 1.3.x, Plotly 5.15.x
- Raspberry Pi specific: RPi.GPIO, gpiozero, picamera2, sense-hat

## Development Notes

### File Structure Discrepancy
- Documentation references `Dockerfile.modern` but the actual file is `Dockerfile`
- The docker-compose.yml references `dockerfile: Dockerfile.modern` but should use `Dockerfile`
- The build.sh script defaults to `Dockerfile.modern` but should default to `Dockerfile`

### Legacy vs Modern
- Modern version (this codebase): Python 3.11, pip-based, ~800MB
- Legacy version (separate branch): Python 3.6.6, BerryConda-based, ~1.5GB  

### Security Features
- Runs as non-root user (jovyan)
- Health checks enabled
- No authentication by default (development mode)
- HTTPS available via nginx proxy profile