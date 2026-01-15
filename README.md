# LaTeX Build Watch

A Dockerized LaTeX build system that watches a `src/` directory and regenerates PDFs automatically.

## Project Architecture

```
.
├── src/              # TeX sources (each .tex becomes a PDF)
├── fonts/            # Custom fonts bundled into the Docker image
├── build/            # Intermediate build artifacts (.aux, .nav, .toc)
├── out/              # Final compiled PDFs
├── Dockerfile        # Multi-stage build for LaTeX environment
└── docker-compose.yml# Container configuration with volume mounts
```

### Build System
- Multi-stage Docker build for optimized image size
- Base stage: LaTeX packages and dependencies
- Builder stage: Font installation and build environment
- `make all` builds every `.tex` in `src/` and moves final PDFs to `out/`
- `make watch` spins up Docker Compose and runs the file watcher
- File watcher automatically rebuilds and moves PDFs to `out/`
- Volume mounts keep PDFs and intermediates on the host

## Quick Start

```bash
# Build the Docker image
docker compose build

# Compile every TeX source in src/
make all

# Live watch mode (auto rebuild on changes)
make watch

# Stop container and clean artifacts
make clean
```

## Features
- Live preview with auto-rebuild
- Docker-based isolated build environment
