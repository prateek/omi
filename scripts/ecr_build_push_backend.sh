#!/usr/bin/env bash
set -euo pipefail

REGION=${AWS_REGION:-"us-east-1"}
REPO_NAME=${REPO_NAME:-"omi-backend"}
IMAGE_TAG=${IMAGE_TAG:-"latest"}

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

echo "Using account: $ACCOUNT_ID, region: $REGION, repo: $REPO_NAME, tag: $IMAGE_TAG"

aws ecr describe-repositories --repository-names "$REPO_NAME" --region "$REGION" >/dev/null 2>&1 || \
  aws ecr create-repository --repository-name "$REPO_NAME" --region "$REGION" >/dev/null

aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com"

IMAGE_URI="$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/$REPO_NAME:$IMAGE_TAG"

echo "Building image $IMAGE_URI"
docker build -f backend/Dockerfile -t "$IMAGE_URI" .

echo "Pushing $IMAGE_URI"
docker push "$IMAGE_URI"

echo "Image pushed: $IMAGE_URI"

