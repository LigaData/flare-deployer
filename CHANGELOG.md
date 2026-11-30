# Changelog

## 4.1.2 (2026-11-22)
Security maintenance release; no functional change.
- `dismain`: AlmaLinux security updates re-applied (libxml2 ALSA-2026:98468 for CVE-2026-6653,
  curl ALSA-2026:100686 for CVE-2026-8927).
- Deployer: helm and kubectl replaced by builds on a patched Go toolchain (CVE-2026-97040 reported on
  the Marketplace base image); same helm 4.3 and kubectl 1.37 versions.

## 4.1.1 (2026-11-10)
- Setup job never exits non-zero before its deadline: connection errors, DNS failures, non-JSON and
  5xx answers while the UI or the environment master is still starting are logged and retried
  (Google's verifier saw the job crash-loop on a warm cluster where the UI answered before PostgreSQL
  was ready). Job backoffLimit raised to 10.
- publishedVersion 4.1.1; deployer and the six product images tagged 4.1.1 (the deployer resolves
  product images by publishedVersion, so the build script now adds that tag).

## 4.1.0 (2026-11-09)
- First Google Cloud Marketplace release of the Data Flare deployer: control plane, built-in engine,
  ready-to-use `dev` environment, Redis, optional in-cluster PostgreSQL, setup job (environment
  registration and pipeline user), verification tester.
- Storage: new `storage.accessMode` (default ReadWriteOnce on `standard-rwo`, so the deployer works on
  any GKE cluster; pods sharing a volume are co-scheduled on one node). ReadWriteMany with
  `standard-rwx` remains the multi-node production layout. Default volume size 100Gi.
- Lower pod resource requests (evaluation footprint: about 2 vCPU / 6 GiB for the control plane,
  1.5 vCPU / 4.5 GiB per environment); limits unchanged.
- Deployer waits up to 1500 s for the application to become ready (was the 300 s default), after
  Google's verifier timed out on fresh clusters.
