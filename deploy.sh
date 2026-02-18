#!/bin/bash

set -e

# ----------------------------------------
# Validate Input
# ----------------------------------------

if [ -z "$1" ]; then
  echo "Usage: ./deploy.sh <zipfile> [-minor|-major]"
  exit 1
fi

ZIP_FILE=$1
BUMP_TYPE=${2:-patch}

if [ ! -f "$ZIP_FILE" ]; then
  echo "Zip file not found: $ZIP_FILE"
  exit 1
fi

if [ ! -f "config.env" ]; then
  echo "config.env not found"
  exit 1
fi

if [ ! -f "version.txt" ]; then
  echo "version.txt not found"
  exit 1
fi

# ----------------------------------------
# Load Config
# ----------------------------------------

source config.env

# ----------------------------------------
# Read Version
# ----------------------------------------

CURRENT_VERSION=$(cat version.txt | tr -d '[:space:]')
VERSION_NUMBER=${CURRENT_VERSION#v}

IFS='.' read -r MAJOR MINOR PATCH <<< "$VERSION_NUMBER"

PATCH=${PATCH:-0}

# ----------------------------------------
# Bump Version
# ----------------------------------------

case $BUMP_TYPE in
  -major)
    MAJOR=$((MAJOR + 1))
    MINOR=0
    PATCH=0
    ;;
  -minor)
    MINOR=$((MINOR + 1))
    PATCH=0
    ;;
  patch)
    PATCH=$((PATCH + 1))
    ;;
  *)
    echo "Invalid bump type. Use -minor or -major"
    exit 1
    ;;
esac

NEW_VERSION="v$MAJOR.$MINOR.$PATCH"
IMAGE="$REGISTRY/$IMAGE_NAME:$NEW_VERSION"

echo "Deploying: $IMAGE"

# ----------------------------------------
# Upload Zip
# ----------------------------------------

scp "$ZIP_FILE" $REMOTE_HOST:$REMOTE_PATH

# ----------------------------------------
# Remote Build & Push
# ----------------------------------------

ssh $REMOTE_HOST << EOF
  set -e
  cd $REMOTE_PATH
  unzip -o $ZIP_FILE
  docker build . -t $IMAGE
  docker push $IMAGE
EOF

# ----------------------------------------
# Kubernetes Update
# ----------------------------------------

kubectl set image deployment/$DEPLOYMENT \
  $CONTAINER=$IMAGE \
  -n $NAMESPACE

kubectl rollout status deployment/$DEPLOYMENT -n $NAMESPACE

# ----------------------------------------
# Update Version File AFTER Success
# ----------------------------------------

echo $NEW_VERSION > version.txt

echo "Deployment successful."
echo "Version updated to $NEW_VERSION"
