#!/bin/bash

set -euo pipefail

PROJECT="three-tier-app"
FORCE_BUILD=${FORCE_BUILD:-false}

# -----------------------------
# Logging
# -----------------------------
info() { echo -e "\033[1;34m[INFO]\033[0m $1"; }
warn() { echo -e "\033[1;33m[WARN]\033[0m $1"; }
err()  { echo -e "\033[1;31m[ERROR]\033[0m $1"; }

# -----------------------------
# Check login
# -----------------------------
check_login() {
  if ! oc whoami &>/dev/null; then
    err "Not logged in to OpenShift"
    exit 1
  fi
}

# -----------------------------
# Cleanup old resources (CRC safe reset)
# -----------------------------
cleanup() {
  info "Cleaning old resources..."

  oc delete statefulset postgres redis --ignore-not-found=true
  oc delete deployment backend frontend --ignore-not-found=true

  oc delete pvc -l app=postgres --ignore-not-found=true
  oc delete pvc -l app=redis --ignore-not-found=true

  sleep 3
}

# -----------------------------
# Project setup
# -----------------------------
create_project() {
  info "Using project: $PROJECT"

  oc new-project $PROJECT 2>/dev/null || oc project $PROJECT >/dev/null

  oc apply -f openshift/00-namespace.yaml || true
}

# -----------------------------
# Infra layer
# -----------------------------
deploy_infra() {
  info "Deploying INFRA layer"

  oc apply -f openshift/infra/secrets.yaml
  oc apply -f openshift/infra/configmap.yaml
  oc apply -f openshift/infra/services.yaml
  oc apply -f openshift/infra/route.yaml
  oc apply -f openshift/infra/hpa.yaml || true
}

# -----------------------------
# Data layer (Stateful apps)
# -----------------------------
deploy_data() {
  info "Deploying DATA layer"

  oc apply -f openshift/data/redis.yaml
  oc apply -f openshift/data/postgres.yaml

  info "Waiting for PVCs to bind..."
  oc wait --for=condition=Bound pvc --all --timeout=180s || warn "PVC binding timeout"
}

# -----------------------------
# Smart build logic
# -----------------------------
build_images() {
  info "Deploying BuildConfigs"
  oc apply -f openshift/build/

  if [ "$FORCE_BUILD" = "true" ]; then
    info "FORCE_BUILD=true → rebuilding images"

    oc start-build backend-build --from-dir=./backend --follow || warn "Backend build failed"
    oc start-build frontend-build --from-dir=./frontend --follow || warn "Frontend build failed"
  else
    info "Skipping builds (set FORCE_BUILD=true to rebuild images)"
  fi
}

# -----------------------------
# App layer
# -----------------------------
deploy_apps() {
  info "Deploying APPLICATION layer"
  oc apply -f openshift/app/
}

# -----------------------------
# Wait for readiness
# -----------------------------
wait_ready() {
  info "Waiting for pods to be Ready..."
  oc wait --for=condition=Ready pods --all --timeout=240s || warn "Some pods not ready yet"
}

# -----------------------------
# Final status
# -----------------------------
verify() {
  echo ""
  info "==== PODS ===="
  oc get pods

  echo ""
  info "==== SERVICES ===="
  oc get svc

  echo ""
  info "==== ROUTES ===="
  oc get route

  echo ""
  info "==== PVCs ===="
  oc get pvc

  echo ""
  info "Deployment completed successfully 🚀"
}

# -----------------------------
# Main flow
# -----------------------------
main() {
  check_login
  cleanup
  create_project
  deploy_infra
  deploy_data
  build_images
  deploy_apps
  wait_ready
  verify
}

main
