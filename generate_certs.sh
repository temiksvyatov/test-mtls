#!/usr/bin/env bash
set -euo pipefail

CERTS_DIR="${CERTS_DIR:-./certs}"
mkdir -p "${CERTS_DIR}"

CA_KEY="${CERTS_DIR}/ca-key.pem"
CA_CERT="${CERTS_DIR}/ca-cert.pem"

SERVER_KEY="${CERTS_DIR}/server-key.pem"
SERVER_CSR="${CERTS_DIR}/server.csr"
SERVER_CERT="${CERTS_DIR}/server-cert.pem"

CLIENT_KEY="${CERTS_DIR}/client-key.pem"
CLIENT_CSR="${CERTS_DIR}/client.csr"
CLIENT_CERT="${CERTS_DIR}/client-cert.pem"

OPENSSL_CONFIG="${CERTS_DIR}/openssl.cnf"

echo "Generating OpenSSL config at ${OPENSSL_CONFIG}..."
cat > "${OPENSSL_CONFIG}" << 'EOF'
[ req ]
default_bits       = 2048
distinguished_name = req_distinguished_name
req_extensions     = v3_req
prompt             = no

[ req_distinguished_name ]
countryName                 = RU
stateOrProvinceName         = Moscow
localityName                = Moscow
organizationName            = DemoOrg
commonName                  = demo.local

[ v3_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true
keyUsage = critical, digitalSignature, cRLSign, keyCertSign

[ v3_req ]
basicConstraints = CA:FALSE
keyUsage = critical, digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth, clientAuth

[ server_cert ]
basicConstraints = CA:FALSE
keyUsage = critical, digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth, clientAuth
subjectAltName = @alt_names_server

[ client_cert ]
basicConstraints = CA:FALSE
keyUsage = critical, digitalSignature, keyEncipherment
extendedKeyUsage = clientAuth

[ alt_names_server ]
DNS.1 = server
DNS.2 = localhost
EOF

echo "Generating CA key and certificate..."
openssl genrsa -out "${CA_KEY}" 2048
openssl req -x509 -new -nodes -key "${CA_KEY}" -sha256 -days 3650 \
  -out "${CA_CERT}" -config "${OPENSSL_CONFIG}" -extensions v3_ca

echo "Generating SERVER key and CSR..."
openssl genrsa -out "${SERVER_KEY}" 2048
openssl req -new -key "${SERVER_KEY}" -out "${SERVER_CSR}" \
  -subj "/C=RU/ST=Moscow/L=Moscow/O=DemoOrg/CN=server"

echo "Signing SERVER certificate with CA..."
openssl x509 -req -in "${SERVER_CSR}" -CA "${CA_CERT}" -CAkey "${CA_KEY}" \
  -CAcreateserial -out "${SERVER_CERT}" -days 3650 -sha256 \
  -extfile "${OPENSSL_CONFIG}" -extensions server_cert

echo "Generating CLIENT key and CSR..."
openssl genrsa -out "${CLIENT_KEY}" 2048
openssl req -new -key "${CLIENT_KEY}" -out "${CLIENT_CSR}" \
  -subj "/C=RU/ST=Moscow/L=Moscow/O=DemoOrg/CN=client"

echo "Signing CLIENT certificate with CA..."
openssl x509 -req -in "${CLIENT_CSR}" -CA "${CA_CERT}" -CAkey "${CA_KEY}" \
  -CAcreateserial -out "${CLIENT_CERT}" -days 3650 -sha256 \
  -extfile "${OPENSSL_CONFIG}" -extensions client_cert

echo "Certificates generated in ${CERTS_DIR}:"
ls -1 "${CERTS_DIR}"

