**Title:** Argo CD 3.6.6 (Helm 4.3.3) fails to render charts whose values.schema.json uses a remote `$ref`

### Describe the bug

After upgrading Argo CD from 3.6.4 to 3.6.6 (there is no 3.6.5 release), Applications whose Helm chart (or any subchart) has a `values.schema.json` with an `http(s)://` or `file://` `$ref` stop rendering. Manifest generation fails with:

```
external schema $ref resolution is not supported: <url>
```

3.6.6 bumps the bundled Helm from 4.3.2 to 4.3.3. Helm 4.3.3 is a security release for [GHSA-93vf-7wpc-3qjq](https://github.com/helm/helm/security/advisories/GHSA-93vf-7wpc-3qjq) and no longer resolves external schema `$ref`s ([Helm blog post](https://helm.sh/blog/security-release-v4.3.3-v3.22.2/)). Helm has no flag to re-enable them; the only bypass is `--skip-schema-validation`. The breakage is being discussed upstream in https://github.com/helm/helm/issues/33046 ("Breaking changes in patch release v4.3.3 without recourse").

The behaviour change is in Helm, not Argo CD, but it arrives in an Argo CD **patch** release with no mention in the release notes or upgrade docs, and it breaks widely used charts (for example the Immich chart 0.13.4, which references the bjw-s common schema: immich-app/immich-charts#428).

### To Reproduce

Minimal chart:

`Chart.yaml`
```yaml
apiVersion: v2
name: ref-repro
version: 0.1.0
```

`values.yaml`
```yaml
memory: 64Mi
```

`values.schema.json`
```json
{
  "$schema": "https://json-schema.org/draft-07/schema#",
  "type": "object",
  "properties": {
    "memory": {
      "$ref": "https://raw.githubusercontent.com/yannh/kubernetes-json-schema/master/v1.33.0/_definitions.json#/definitions/io.k8s.apimachinery.pkg.api.resource.Quantity"
    }
  }
}
```

`templates/configmap.yaml`
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Release.Name }}-ref-repro
data:
  memory: {{ .Values.memory | quote }}
```

Repo with the chart and an Application manifest: https://github.com/ATGardner/helm-ref-repro

1. Apply `argocd-application.yaml` from that repo (plain Helm source, no extra options).
2. On Argo CD 3.6.4 the app renders and syncs.
3. On Argo CD 3.6.6 the app goes to `Unknown` / ComparisonError with the error above.

The same thing with Helm directly:

```
helm-v4.3.2 template repro ./chart                           # renders the ConfigMap
helm-v4.3.3 template repro ./chart                           # fails: external schema $ref resolution is not supported
helm-v4.3.3 template repro ./chart --skip-schema-validation  # renders
```

### Expected behavior

One or more of:

- Call out the Helm 4.3.3 change in the 3.6.6 release notes / upgrade guide, with the workaround (`spec.source.helm.skipSchemaValidation: true`).
- (Optional) A way to keep schema validation but tolerate external `$ref`s, if Helm ever exposes one.

### Workaround

Set `skipSchemaValidation: true` under `spec.source.helm` for the affected Application. This disables all schema validation for the chart, not only the remote refs.

### Version

```
argocd: v3.6.6 (bundled helm v4.3.3)
last working: v3.6.4 (bundled helm v4.3.2)
```

### Related

- Helm advisory: https://github.com/helm/helm/security/advisories/GHSA-93vf-7wpc-3qjq
- Helm issue: https://github.com/helm/helm/issues/33046 (Breaking changes in patch release v4.3.3 without recourse)
- immich-app/immich-charts#428, dagster-io/dagster#34556 (same break in other charts)
