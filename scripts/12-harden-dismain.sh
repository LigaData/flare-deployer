#!/usr/bin/env bash
# Rebuilds dismain:<track> on top of itself with the current AlmaLinux security updates (Marketplace's
# vulnerability scan compares against the newest errata), tags it <track> and <version>, pushes and
# annotates it. Run before 20-build-deployer.sh whenever the scan reports OS packages in dismain.
. "$(dirname "$0")/env.sh"
gcloud auth configure-docker us-docker.pkg.dev --quiet
src="$DEST/dismain:$MP_TRACK"
echo "== hardening $src -> $DEST/dismain:{$MP_TRACK,$MP_VERSION}"
docker build --platform linux/amd64 --provenance=false --sbom=false --pull --no-cache \
  --build-arg "SRC=$src" -f "$PKG/hardened/dismain.Dockerfile" \
  -t "$DEST/dismain:$MP_TRACK" -t "$DEST/dismain:$MP_VERSION" "$PKG/hardened"
docker push "$DEST/dismain:$MP_TRACK"; docker push "$DEST/dismain:$MP_VERSION"
"$HERE/15-annotate-images.sh" dismain
docker run --rm --platform linux/amd64 --entrypoint rpm "$DEST/dismain:$MP_VERSION" -q libxml2 curl-minimal libcurl-minimal
