#!/bin/sh

if [ ! -f /usr/local/bin/certutil ]; then
	echo >&2 "certutil is not installed, exiting ..."
	exit 1
fi

DAYS='3650'
NAME='uhttpd'
TMP_DIR='/var/tmp'
CA_KEY="${TMP_DIR}/myCA.key"
CA_PEM="${TMP_DIR}/myCA.pem"
CA_SRL="${TMP_DIR}/myCA.srl"
PRV_KEY="${TMP_DIR}/${NAME}.key"
PRV_CRT="${TMP_DIR}/${NAME}.crt"
PRV_CSR="${TMP_DIR}/${NAME}.csr"
PRV_EXT="${TMP_DIR}/${NAME}.ext"

C='RU'
ST='Tatarstan'
L='Kazan'
O='OpenWrt'
OU='OpenWrt'
CN='router'
# CN='extender'
IP='192.168.1.1'
# IP='192.168.1.100'
PASS="$(date +%s | sha256sum | base64 | head -c 32)"

#####################################
# Create config file for extensions #
#####################################
cat <<- END > "$PRV_EXT"
	authorityKeyIdentifier = keyid, issuer
	basicConstraints       = CA:FALSE
	keyUsage               = nonRepudiation, digitalSignature, keyEncipherment, dataEncipherment
	subjectAltName         = @alt_names

	[alt_names]
	DNS.1                  = $CN
	IP.1                   = $IP
END

##################################
# Become a Certificate Authority #
##################################
# Generate private key
openssl genrsa -des3 -passout pass:${PASS} -out "$CA_KEY" 2048
# Generate root certificate
openssl req -x509 -new -passin pass:${PASS} -nodes -key "$CA_KEY" -sha256 -days "$DAYS" -out "$CA_PEM" -subj "/C=${C}/ST=${ST}/L=${L}/O=${O}/OU=${OU}/CN=${CN}"

################################
# Create CA-signed certificate #
################################
# Generate a private key
openssl genrsa -out "$PRV_KEY" 2048
# Create a certificate-signing request
openssl req -new -key "$PRV_KEY" -out "$PRV_CSR" -subj "/C=${C}/ST=${ST}/L=${L}/O=${O}/OU=${OU}/CN=${CN}"
# Create the signed certificate
openssl x509 -req -passin pass:${PASS} -in "$PRV_CSR" -CA "$CA_PEM" -CAkey "$CA_KEY" -CAcreateserial -out "$PRV_CRT" -days "$DAYS" -sha256 -extfile "$PRV_EXT"

################################
# Import CA-signed certificate #
################################
if ! certutil -d sql:$HOME/.pki/nssdb -L | grep -Fq "$CN - $O"; then
	certutil -d sql:${HOME}/.pki/nssdb -A -t 'CT,C,C' -n "$CN - $O" -i "$CA_PEM"
fi
rm "$CA_KEY" "$CA_SRL" "$PRV_EXT" "$PRV_CSR"

cat <<- INFO

	1. Place "$PRV_CRT" and "$PRV_KEY" files in /etc of OpenWrt server
	2. Issue /etc/init.d/uhttpd restart
INFO
