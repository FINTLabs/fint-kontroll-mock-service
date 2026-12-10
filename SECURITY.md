# Security maintenance

## Security changes

This service runs Mockoon as a network-facing mock API. The container and
deployment are deliberately hardened as follows:

- Node.js 24 is used instead of the end-of-life Node.js 14 runtime.
- `@mockoon/cli` is pinned to 9.10.0. This includes the fixes introduced in
  9.9.0 for the multipart prototype-pollution advisory and is newer than the
  releases affected by the unauthenticated admin API and request-body DoS
  advisories.
- Mockoon's admin API is disabled. It is enabled by default upstream and must
  not be exposed by this service.
- Request bodies are limited to 10 MB to bound memory consumption from clients.
- File logging is disabled, allowing the container root filesystem to remain
  read-only. Application logs are written to standard output instead.
- The image runs as the dedicated, non-root UID/GID `10001`; the Kubernetes
  pod enforces that identity, the runtime-default seccomp profile, no Linux
  capabilities, and no privilege escalation.
- The pod does not receive a Kubernetes service-account token because it does
  not call the Kubernetes API.
- Every third-party GitHub Action in the deployment workflow is pinned to the
  immutable commit for its reviewed release. Keep the version comment in sync
  when deliberately updating a pin.

## Updating dependencies

When updating the image, keep a Node.js version that is supported by both the
Node.js project and Mockoon. Before merging a version change:

1. Review Mockoon security advisories and release notes.
2. Build the image and start it with the checked-in `data/FINT.json`.
3. Confirm a representative endpoint returns the expected response and that
   `/mockoon-admin` is unavailable.
4. Scan the resulting image in CI or the container registry, and pin the base
   image by digest in the deployment process when a release is promoted.

`latest` in the base Kustomize manifest is only a placeholder: the deployment
workflow replaces it with the commit-specific image tag it builds. Do not
deploy an unreviewed mutable image tag outside that workflow.
