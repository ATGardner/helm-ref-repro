# Helm 4.3.3 remote `$ref` repro (Argo CD 3.6.6)

- `chart/` is the minimal chart: one value, one ConfigMap, and a `values.schema.json` with a single https `$ref`.
- `repro.sh` downloads Helm 4.3.2 and 4.3.3 from get.helm.sh and runs `helm template` with each, then 4.3.3 with `--skip-schema-validation`.
- `argocd-application.yaml` is an Application to show it in Argo CD (fill in repoURL).
- `argo-cd-issue.md` is the draft issue body.

Expected: 4.3.2 renders, 4.3.3 fails with `external schema $ref resolution is not supported: https://raw.githubusercontent.com/...`, the skip flag renders.

Upstream Helm issue: https://github.com/helm/helm/issues/33046
