#!/bin/sh
set -e

# The runner sets an INPUT_<NAME> variable for every input. log-level comes
# as OKTETO_LOG_LEVEL (see action.yml), because INPUT_LOG-LEVEL isn't a
# valid shell variable name. Stray whitespace is dropped, as the unquoted
# positional arguments did before.
trim() {
  printf '%s' "$1" | tr -d '[:space:]'
}

token=$(trim "$INPUT_TOKEN")
url=$(trim "$INPUT_URL")
namespace=$(trim "$INPUT_NAMESPACE")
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

if [ -z "$token" ]; then
  echo "Okteto API token is required"
  exit 1
fi

# https://docs.github.com/en/actions/monitoring-and-troubleshooting-workflows/enabling-debug-logging
# https://docs.github.com/en/actions/learn-github-actions/variables#default-environment-variables
if [ "$RUNNER_DEBUG" = "1" ]; then
  log_level="debug"
fi

args="$url"
if [ -n "$namespace" ]; then
  args="$args --namespace=$namespace"
fi
if [ -n "$log_level" ]; then
  args="$args --log-level=$log_level"
fi

# The okteto CLI reads OKTETO_TOKEN, in both commands below.
export OKTETO_TOKEN="$token"

echo "running: okteto context use $args"
okteto context use $args

echo "running: okteto kubeconfig"
okteto kubeconfig
