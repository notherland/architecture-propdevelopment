#!/usr/bin/env bash
set -euo pipefail

CERTS="$(dirname "$0")/certs"
mkdir -p "$CERTS"

CA_CRT="${HOME}/.minikube/ca.crt"
CA_KEY="${HOME}/.minikube/ca.key"

# ivanova — аналитик, petrov — разработка
for spec in "ivanova/analysts" "petrov/devs"; do
  user="${spec%/*}"
  group="${spec#*/}"

  openssl genrsa -out "$CERTS/${user}.key" 2048
  openssl req -new -key "$CERTS/${user}.key" -out "$CERTS/${user}.csr" -subj "/CN=${user}/O=${group}"
  openssl x509 -req -in "$CERTS/${user}.csr" -CA "$CA_CRT" -CAkey "$CA_KEY" -CAcreateserial -out "$CERTS/${user}.crt" -days 365

  kubectl config set-credentials "$user" --client-certificate="$CERTS/${user}.crt" --client-key="$CERTS/${user}.key" --embed-certs=true
  kubectl config set-context "$user" --cluster=minikube --user="$user"
done
