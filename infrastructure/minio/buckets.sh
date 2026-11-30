#!/bin/sh
set -e

mc alias set rigcraft http://minio:9000 "${MINIO_ROOT_USER}" "${MINIO_ROOT_PASSWORD}"
mc mb --ignore-existing "rigcraft/${MINIO_BUCKET}"
mc anonymous set download "rigcraft/${MINIO_BUCKET}"
echo "MinIO bucket '${MINIO_BUCKET}' ready with public-read download policy."
