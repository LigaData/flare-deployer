# Hardened copy of the environment-service image for Marketplace: applies the AlmaLinux security
# updates and removes the Google Cloud CLI packages (gcloud, anthoscli, gke-gcloud-auth-plugin) and
# pip, which carry Go/Python CVEs and are not used at runtime (the service talks to Kubernetes through
# its Java client with the pod's service account). Build arg SRC = the mirrored original image.
ARG SRC
FROM ${SRC}
USER root
RUN set -e; \
    dnf -y remove google-cloud-cli google-cloud-cli-anthoscli google-cloud-cli-gke-gcloud-auth-plugin python3-pip 2>/dev/null || true; \
    rm -f /etc/yum.repos.d/google-cloud-sdk.repo /etc/yum.repos.d/google-cloud*.repo; \
    rm -rf /usr/lib64/google-cloud-sdk /root/.config/gcloud; \
    dnf -y update --security --refresh || dnf -y update; \
    dnf -y clean all; rm -rf /var/cache/dnf /var/cache/yum /var/log/dnf* /var/log/hawkey.log
