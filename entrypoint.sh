#!/bin/sh
set -e

# action.yml passes the inputs as OKTETO_* variables, which the okteto CLI
# also reads. Stray whitespace is dropped, as the unquoted positional
# arguments did before.
trim() {
  printf '%s' "$1" | tr -d '[:space:]'
}

export OKTETO_TOKEN="$(trim "$OKTETO_TOKEN")"
export OKTETO_URL="$(trim "$OKTETO_URL")"
export OKTETO_NAMESPACE="$(trim "$OKTETO_NAMESPACE")"
log_level=$(trim "$OKTETO_LOG_LEVEL")

if [ -n "$OKTETO_CA_CERT" ]; then
  echo "Custom certificate is provided"
  echo "$OKTETO_CA_CERT" > /etc/ssl/certs/okteto_ca_cert.pem
  if command -v update-ca-certificates > /dev/null 2>&1; then
    mkdir -p /usr/local/share/ca-certificates
    cp /etc/ssl/certs/okteto_ca_cert.pem /usr/local/share/ca-certificates/okteto_ca_cert.crt
    update-ca-certificates
  fi
fi

if [ -z "$OKTETO_TOKEN" ]; then
  echo "Okteto API token is required"
  exit 1
fi

# https://docs.github.com/en/actions/monitoring-and-troubleshooting-workflows/enabling-debug-logging
# https://docs.github.com/en/actions/learn-github-actions/variables#default-environment-variables
if [ "$RUNNER_DEBUG" = "1" ]; then
  log_level="debug"
fi

args="$OKTETO_URL"
if [ -n "$OKTETO_NAMESPACE" ]; then
  args="$args --namespace=$OKTETO_NAMESPACE"
fi
if [ -n "$log_level" ]; then
  args="$args --log-level=$log_level"
fi

echo "running: okteto context use $args"
okteto context use $args

echo "running: okteto kubeconfig"
okteto kubeconfig
