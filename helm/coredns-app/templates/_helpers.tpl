{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimAll "-._" -}}
{{- end -}}

{{/*
Common labels
*/}}
{{- define "labels.common" -}}
{{ include "labels.selector" . }}
app.kubernetes.io/managed-by: {{ .Release.Service | quote }}
app.kubernetes.io/name: {{ .Values.name | quote }}
app.kubernetes.io/instance: {{ .Release.Name | quote }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
giantswarm.io/service-type: "{{ .Values.serviceType }}"
helm.sh/chart: {{ include "chart" . | quote }}
kubernetes.io/cluster-service: "true"
kubernetes.io/name: "CoreDNS"
application.giantswarm.io/team: {{ index .Chart.Annotations "io.giantswarm.application.team" | quote }}
{{- end -}}

{{/*
Selector labels
*/}}
{{- define "labels.selector" -}}
k8s-app: {{ .Values.name | quote }}
{{- end -}}

{{/*
Render the CoreDNS cache directive. Call via include with a dict context:
  (dict "zone" $zone "ctx" $)
The zone's cache config is read from $zone.cache (may be absent — built-in defaults
then apply). When the zone's success TTL is unset, the deprecated configmap.cache is
consulted as a fallback, then the built-in default 30 applies. When the zone has no
cache.servfail.duration key, the optional "servfailDefault" param is rendered instead.
*/}}
{{- define "coredns.cacheBlock" -}}
{{- $c := .zone.cache | default dict }}
{{- $success := $c.success | default dict }}
{{- $denial := $c.denial | default dict }}
{{- $successCapacity := $success.capacity | default 9984 }}
{{- $successTTL := coalesce $success.ttl .ctx.Values.configmap.cache | default 30 }}
{{- $denialCapacity := $denial.capacity | default 9984 }}
{{- $denialTTL := $denial.ttl | default 5 -}}
cache{{- if $c.ttl }} {{ $c.ttl }}{{- end }}{{- with $c.zones }} {{ join " " . }}{{- end }} {
  success {{ $successCapacity }} {{ $successTTL }}{{- if not (kindIs "invalid" $success.minTTL) }} {{ $success.minTTL }}{{- end }}
  denial {{ $denialCapacity }} {{ $denialTTL }}{{- if not (kindIs "invalid" $denial.minTTL) }} {{ $denial.minTTL }}{{- end }}
  {{- with $c.prefetch }}{{- if .amount }}
  prefetch {{ .amount }}{{- with .duration }} {{ . }}{{- end }}{{- with .percentage }} {{ . }}%{{- end }}
  {{- end }}{{- end }}
  {{- if and $c.serveStale $c.serveStale.enabled }}
  serve_stale{{- with $c.serveStale.duration }} {{ . }}{{- end }}{{- with $c.serveStale.refreshMode }} {{ . }}{{- with $c.serveStale.verifyTimeout }} {{ . }}{{- end }}{{- end }}
  {{- end }}
  {{- $servfail := $c.servfail | default dict }}
  {{- $servfailDuration := ternary $servfail.duration .servfailDefault (hasKey $servfail "duration") }}
  {{- with $servfailDuration }}
  servfail {{ . }}
  {{- end }}
  {{- if and $c.disable $c.disable.success }}
  disable success{{- with $c.disable.successZones }} {{ join " " . }}{{- end }}
  {{- end }}
  {{- if and $c.disable $c.disable.denial }}
  disable denial{{- with $c.disable.denialZones }} {{ join " " . }}{{- end }}
  {{- end }}
  {{- if $c.keepttl }}
  keepttl
  {{- end }}
}
{{- end -}}

{{/*
Render a CoreDNS forward directive. Call via include with a dict context:
  (dict "zone" $zone "compat" "true" "ctx" $)
The zone's forward config is read from $zone.forward, a structured map that mirrors
the CoreDNS forward block parameters (https://coredns.io/plugins/forward/). Only a
representative subset of parameters is wired up today; extend it by appending one line
to the option list below, plus a documented key in values.yaml and values.schema.json.

Backward compatibility: only when the "compat" param is truthy (the public "." zone) are
the deprecated configmap.forward / configmap.forwardOptions strings consulted as a fallback.
*/}}
{{- define "coredns.forwardBlock" -}}
{{- $f := .zone.forward | default dict }}
{{- $compat := .compat }}
{{- $upstreams := $f.to }}
{{- if $upstreams }}
{{- $lines := list }}
{{- with $f.except }}{{ $lines = append $lines (printf "except %s" (join " " .)) }}{{ end }}
{{- if $f.forceTCP }}{{ $lines = append $lines "force_tcp" }}{{ end }}
{{- if $f.preferUDP }}{{ $lines = append $lines "prefer_udp" }}{{ end }}
{{- with $f.expire }}{{ $lines = append $lines (printf "expire %v" .) }}{{ end }}
{{- with $f.maxAge }}{{ $lines = append $lines (printf "max_age %v" .) }}{{ end }}
{{- if not (kindIs "invalid" $f.maxIdleConns) }}{{ $lines = append $lines (printf "max_idle_conns %v" $f.maxIdleConns) }}{{ end }}
{{- if not (kindIs "invalid" $f.maxFails) }}{{ $lines = append $lines (printf "max_fails %v" $f.maxFails) }}{{ end }}
{{- if not (kindIs "invalid" $f.maxConnectAttempts) }}{{ $lines = append $lines (printf "max_connect_attempts %v" $f.maxConnectAttempts) }}{{ end }}
{{- with $f.dohMethod }}{{ $lines = append $lines (printf "doh_method %v" .) }}{{ end }}
{{- with $f.tls }}
{{- if and .cert .key .ca }}{{ $lines = append $lines (printf "tls %s %s %s" .cert .key .ca) }}
{{- else if and .cert .key }}{{ $lines = append $lines (printf "tls %s %s" .cert .key) }}
{{- else if .ca }}{{ $lines = append $lines (printf "tls %s" .ca) }}
{{- else if .enabled }}{{ $lines = append $lines "tls" }}{{ end }}
{{- end }}
{{- with $f.tlsServername }}{{ $lines = append $lines (printf "tls_servername %v" .) }}{{ end }}
{{- with $f.policy }}{{ $lines = append $lines (printf "policy %v" .) }}{{ end }}
{{- with $f.healthCheck }}{{ $lines = append $lines (printf "health_check %v" .) }}{{ end }}
{{- if not (kindIs "invalid" $f.maxConcurrent) }}{{ $lines = append $lines (printf "max_concurrent %v" $f.maxConcurrent) }}{{ end }}
{{- with $f.next }}{{ $lines = append $lines (printf "next %s" (join " " .)) }}{{ end }}
{{- if $f.nextOnNodata }}{{ $lines = append $lines "next_on_nodata" }}{{ end }}
{{- if $f.failfastAllUnhealthyUpstreams }}{{ $lines = append $lines "failfast_all_unhealthy_upstreams" }}{{ end }}
{{- with $f.failover }}{{ $lines = append $lines (printf "failover %s" (join " " .)) }}{{ end }}
{{- with $f.resolver }}{{ $lines = append $lines (printf "resolver %s" (join " " .)) }}{{ end }}
{{- if and $compat (not $lines) .ctx.Values.configmap.forwardOptions }}
{{- range (.ctx.Values.configmap.forwardOptions | trimAll "\n " | splitList "\n") }}{{ $lines = append $lines . }}{{ end }}
{{- end -}}
forward . {{ join " " $upstreams }}{{ if $lines }} {
{{- range $lines }}
  {{ . }}
{{- end }}
}{{ end }}
{{- else if and $compat .ctx.Values.configmap.forward }}
{{- $lines := list }}
{{- with .ctx.Values.configmap.forwardOptions }}{{ range (. | trimAll "\n " | splitList "\n") }}{{ $lines = append $lines . }}{{ end }}{{ end -}}
forward
{{- range (.ctx.Values.configmap.forward | trimAll "\n " | splitList "\n") }} {{ . }}{{- end }}{{ if $lines }} {
{{- range $lines }}
  {{ . }}
{{- end }}
}{{ end }}
{{- else -}}
forward . /etc/resolv.conf
{{- end }}
{{- end -}}

{{/*
Render a CoreDNS kubernetes directive. Call via include with a dict context:
  (dict "zone" $zone "ctx" $)
The zone names come from $zone.names (joined) and the optional reverse (PTR) ranges
from $zone.cidrs. Kubernetes-plugin parameters are read from $zone.kubernetes, a
structured map that mirrors the CoreDNS kubernetes block parameters
(https://coredns.io/plugins/kubernetes/). Only a representative subset of parameters
is wired up today; extend it by appending one line below, plus a documented key in
values.yaml and values.schema.json.
*/}}
{{- define "coredns.kubernetesBlock" -}}
{{- $k := .zone.kubernetes | default dict -}}
{{- $cidrs := join " " (.zone.cidrs | default list) -}}
kubernetes {{ join " " .zone.names }}{{ with $cidrs }} {{ . }}{{ end }} {
  {{- with $k.endpoint }}
  endpoint {{ . }}
  {{- end }}
  {{- with $k.tls }}{{- if and .cert .key .ca }}
  tls {{ .cert }} {{ .key }} {{ .ca }}
  {{- end }}{{- end }}
  {{- with $k.kubeconfig }}{{- with .path }}
  kubeconfig {{ . }}{{- with $k.kubeconfig.context }} {{ . }}{{- end }}
  {{- end }}{{- end }}
  {{- with $k.apiserverQPS }}
  apiserver_qps {{ . }}
  {{- end }}
  {{- with $k.apiserverBurst }}
  apiserver_burst {{ . }}
  {{- end }}
  {{- with $k.apiserverMaxInflight }}
  apiserver_max_inflight {{ . }}
  {{- end }}
  {{- with $k.namespaces }}
  namespaces {{ join " " . }}
  {{- end }}
  {{- with $k.namespaceLabels }}
  namespace_labels {{ . }}
  {{- end }}
  {{- with $k.labels }}
  labels {{ . }}
  {{- end }}
  pods {{ $k.pods | default "verified" }}
  {{- if $k.endpointPodNames }}
  endpoint_pod_names
  {{- end }}
  {{- with $k.ttl }}
  ttl {{ . }}
  {{- end }}
  {{- if $k.noendpoints }}
  noendpoints
  {{- end }}
  {{- if $k.fallthroughZones }}
  fallthrough {{ join " " $k.fallthroughZones }}
  {{- else if $k.fallthrough }}
  fallthrough
  {{- end }}
  {{- if $k.ignoreEmptyService }}
  ignore empty_service
  {{- end }}
  {{- with $k.multicluster }}
  multicluster {{ join " " . }}
  {{- end }}
  {{- with $k.startupTimeout }}
  startup_timeout {{ . }}
  {{- end }}
}
{{- end -}}

{{/*
Render the CoreDNS log directive. Call via include with a dict context:
  (dict "zone" $zone "ctx" $)
The zone's log classes are read from $zone.log (a list). When absent, the deprecated
configmap.log string is consulted as a fallback, then the built-in default
(denial, error) applies. The block is always emitted so every zone keeps logging.
*/}}
{{- define "coredns.logBlock" -}}
{{- $classes := .zone.log }}
{{- if not $classes }}
{{- $classes = splitList "\n" (.ctx.Values.configmap.log | trimAll "\n ") }}
{{- end }}
{{- if not $classes }}{{ $classes = list "denial" "error" }}{{ end -}}
log . {
{{- range $classes }}
  class {{ . }}
{{- end }}
}
{{- end -}}

{{/*
Render the CoreDNS loadbalance directive. Call via include with a dict context:
  (dict "zone" $zone "ctx" $)
The zone's policy is read from $zone.loadbalance. When absent, the deprecated
loadbalancePolicy is consulted as a fallback, then the built-in default round_robin.
*/}}
{{- define "coredns.loadbalanceBlock" -}}
{{- $policy := coalesce .zone.loadbalance .ctx.Values.loadbalancePolicy | default "round_robin" -}}
loadbalance {{ $policy }}
{{- end -}}

{{/*
coredns.updateStrategy renders a Deployment strategy: the per-Deployment
defaults (controlPlane or workers) with the keys set in the shared
updateStrategy laid over them one by one, so an explicit 0 still wins.
rollingUpdate is dropped for Recreate, and maxUnavailable falls back to 1 when
both it and maxSurge are 0, which the API server rejects.
*/}}
{{- define "coredns.updateStrategy" -}}
{{- $defaults := .defaults | default dict }}
{{- $override := .override | default dict }}
{{- $strategy := omit $defaults "rollingUpdate" }}
{{- range $k, $v := omit $override "rollingUpdate" }}
  {{- if not (kindIs "invalid" $v) }}{{ $_ := set $strategy $k $v }}{{ end }}
{{- end }}
{{- if ne (toString $strategy.type) "Recreate" }}
  {{- $ru := deepCopy ($defaults.rollingUpdate | default dict) }}
  {{- range $k, $v := ($override.rollingUpdate | default dict) }}
    {{- if not (kindIs "invalid" $v) }}{{ $_ := set $ru $k $v }}{{ end }}
  {{- end }}
  {{- $zero := list "0" "0%" }}
  {{- if and (has (toString $ru.maxSurge) $zero) (has (toString $ru.maxUnavailable) $zero) }}
    {{- $_ := set $ru "maxUnavailable" 1 }}
  {{- end }}
  {{- if $ru }}{{ $_ := set $strategy "rollingUpdate" $ru }}{{ end }}
{{- end }}
{{- toYaml $strategy }}
{{- end }}

{{/*
Quote a string as a Corefile token. The Corefile lexer only unescapes \" inside
quotes and keeps every other backslash, so a backslash before a quote or at the
end of the value cannot be represented and fails the render.
*/}}
{{- define "coredns.corefileQuote" -}}
{{- if or (contains "\\\"" .) (hasSuffix "\\" .) }}
{{- fail (printf "template value %q cannot be written in a Corefile: a backslash may not precede a quote or end the value" .) }}
{{- end }}
{{- printf "\"%s\"" (replace "\"" "\\\"" .) }}
{{- end -}}

{{/*
Render the CoreDNS template directives. Call via include with a dict context:
  (dict "zone" $zone)
$zone.template is a map of named template plugin instances, rendered in key order.
Null entries are skipped. match/answer/additional/authority values are quoted, with
only double quotes escaped, since the Corefile lexer keeps every other backslash.
*/}}
{{- define "coredns.templateBlock" -}}
{{- $blocks := list }}
{{- range $name, $t := (.zone.template | default dict) }}
{{- if $t }}
{{- $lines := list }}
{{- with $t.match }}{{ $q := list }}{{ range . }}{{ $q = append $q (include "coredns.corefileQuote" .) }}{{ end }}{{ $lines = append $lines (printf "match %s" (join " " $q)) }}{{ end }}
{{- range $section := list "answer" "additional" "authority" }}
{{- range (get $t $section | default list) }}{{ $lines = append $lines (printf "%s %s" $section (include "coredns.corefileQuote" .)) }}{{ end }}
{{- end }}
{{- with $t.rcode }}{{ $lines = append $lines (printf "rcode %s" .) }}{{ end }}
{{- if kindIs "slice" $t.fallthrough }}{{ with $t.fallthrough }}{{ $lines = append $lines (printf "fallthrough %s" (join " " .)) }}{{ end }}
{{- else if $t.fallthrough }}{{ $lines = append $lines "fallthrough" }}{{ end }}
{{- $head := printf "template %s %s" ($t.class | default "IN") $t.type }}
{{- with $t.zones }}{{ $head = printf "%s %s" $head (join " " .) }}{{ end }}
{{- if $lines }}
{{- $blocks = append $blocks (printf "%s {\n  %s\n}" $head (join "\n  " $lines)) }}
{{- else }}
{{- $blocks = append $blocks $head }}
{{- end }}
{{- end }}
{{- end }}
{{- join "\n" $blocks }}
{{- end -}}
