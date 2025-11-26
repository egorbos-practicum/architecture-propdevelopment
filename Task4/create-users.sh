#!/bin/bash

create_user() {
    local user=$1

    kubectl config use-context minikube
    mkdir $user

    key_file=$user/user.key
    openssl genrsa -out $key_file 2048

    csr_name=$user-csr

    cat <<EOF | kubectl apply -f -
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: $csr_name
spec:
  request: $(openssl req -new -key $key_file -subj "/CN=$user" | base64 | tr -d "\n")
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages:
  - client auth
EOF

    crt_file=$user/user.crt
    ctx_name=$user-context

    kubectl certificate approve $csr_name
    kubectl wait --for=jsonpath='{.status.certificate}' csr/$csr_name
    kubectl get csr $csr_name -o jsonpath='{.status.certificate}'| base64 -d > $crt_file

    kubectl config set-credentials $user --client-key=$key_file --client-certificate=$crt_file --embed-certs=true
    kubectl config set-context $ctx_name --cluster=minikube --user=$user

    echo "Пользователь '$user' создан"
}

create_user "ivanovve"
create_user "petrovsn"
create_user "sidorovev"
create_user "kolosovaie"
create_user "vetrovao"