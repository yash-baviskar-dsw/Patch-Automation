
# Direct Deployment Automation

## Overview

This script automates the frontend release process:

1. Uploads a build `.zip` file to the remote build server.
2. Unzips and builds a Docker image.
3. Pushes the image to the configured container registry.
4. Updates the Kubernetes deployment with the new image.
5. Waits for rollout completion.
6. Bumps the semantic version in `version.txt` after successful deployment.

The script supports semantic versioning with patch, minor, and major increments.

---

## File Structure

```
deploy.sh
config.env
version.txt
```

---

## Configuration

### 1. `config.env`

Defines project-specific deployment configuration.

Example:

```bash
# Docker Registry
REGISTRY="unifyaipublic.azurecr.io"
IMAGE_NAME="dev-fss/middleware-ui"

# Remote Build Server
REMOTE_HOST="dev-access"
REMOTE_PATH="/home/jrspy/unifyai-ui-fss/middle-layer-ui"

# Kubernetes
NAMESPACE="core-engine"
DEPLOYMENT="middle-layer-ui"
CONTAINER="unifyai-ui-container"
```

Each frontend project should have its own `config.env`.

---

### 2. `version.txt`

Must contain a full semantic version in the format:

```
vMAJOR.MINOR.PATCH
```

Example:

```
v2.4.0
```

Do not omit the patch version.

---

## Usage

Make the script executable:

```
chmod +x deploy.sh
```

### Patch Update (Default)

```
./deploy.sh build.zip
```

Example:

```
v2.4.0 → v2.4.1
```

---

### Minor Update

```
./deploy.sh build.zip -minor
```

Example:

```
v2.4.1 → v2.5.0
```

---

### Major Update

```
./deploy.sh build.zip -major
```

Example:

```
v2.5.0 → v3.0.0
```

---

## Versioning Behavior

* Version is read from `version.txt`
* Image is tagged using the new incremented version
* `version.txt` is updated only after successful Kubernetes rollout

---

## Assumptions

* SSH access is configured for `REMOTE_HOST` (e.g., `ssh dev-access`)
* Docker is installed and authenticated on the remote build server
* Kubernetes context is already configured locally
* The deployment has a single container matching `CONTAINER`
* The `.zip` file contains a ready-to-build frontend artifact
* `version.txt` always contains a valid semantic version

---

## Notes

* The script exits immediately on failure (`set -e`)
* Version bump occurs only after successful deployment
* Configuration is externalized to avoid modifying the script per project

---

This setup provides a lightweight, reusable release mechanism for direct deployments without requiring a full CI/CD pipeline.

