# Data Flare Marketplace deployer (Kubernetes app type). The onbuild base packages ./chart/* into
# /data/chart, copies ./schema.yaml to /data/schema.yaml and ./apptest to /data-test. Marketplace runs
# this image as a Job in the customer's cluster: it renders the chart with the parameters from the
# console form and applies the result.

# The base image ships helm and kubectl built with a Go toolchain that Marketplace's vulnerability scan
# reports (CVE-2026-97040, cmd/go and cmd/link). Both are replaced below with the same versions built on
# a patched toolchain: helm from the upstream release (built with Go 1.27.4), kubectl built here from the
# upstream tag with Go 1.26.11. Drop these two stages once the base image carries patched binaries.
FROM --platform=$BUILDPLATFORM golang:1.26.11 AS kubectl
ARG KUBECTL_VERSION=v1.37.2
RUN git clone --quiet --depth 1 --branch "${KUBECTL_VERSION}" https://github.com/kubernetes/kubernetes.git /src \
 && cd /src && KUBE_BUILD_PLATFORMS=linux/amd64 make WHAT=cmd/kubectl \
 && install -m 0755 "$(find _output -type f -name kubectl | head -1)" /kubectl

FROM --platform=$BUILDPLATFORM alpine:3.22 AS helm
ARG HELM_VERSION=v4.3.2
ARG HELM_SHA256=d1c0278d46beab79582d7e50f5b3dc206944ba8e577cde618513fd07daa53983
RUN wget -q -O /helm.tgz "https://get.helm.sh/helm-${HELM_VERSION}-linux-amd64.tar.gz" \
 && echo "${HELM_SHA256}  /helm.tgz" | sha256sum -c - \
 && tar -xzf /helm.tgz -C / && install -m 0755 /linux-amd64/helm /helm

FROM gcr.io/cloud-marketplace-tools/k8s/deployer_helm/onbuild
# deploy_with_tests.sh waits WAIT_FOR_READY_TIMEOUT seconds (default 300) for every Application component
# to become ready. Flare starts six JVMs behind init containers and a setup job that waits for the UI
# and the environment master; on a fresh cluster this takes 10-15 minutes.
ENV WAIT_FOR_READY_TIMEOUT=1500
ENV TESTER_TIMEOUT=600
COPY --from=helm /helm /usr/local/bin/helm
COPY --from=kubectl /kubectl /opt/kubectl/v1.37/kubectl
