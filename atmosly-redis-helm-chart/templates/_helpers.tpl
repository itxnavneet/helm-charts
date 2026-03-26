{{/*
Expand the name of the chart.
*/}}
{{- define "redis.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "redis.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Chart label
*/}}
{{- define "redis.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Namespace
*/}}
{{- define "redis.namespace" -}}
{{- default .Release.Namespace .Values.namespaceOverride }}
{{- end }}

{{/*
Master StatefulSet name
*/}}
{{- define "redis.master.fullname" -}}
{{- printf "%s-master" (include "redis.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Headless service name
*/}}
{{- define "redis.master.headless.fullname" -}}
{{- printf "%s-headless" (include "redis.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Metrics service name
*/}}
{{- define "redis.metrics.fullname" -}}
{{- printf "%s-metrics" (include "redis.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "redis.labels" -}}
helm.sh/chart: {{ include "redis.chart" . }}
{{ include "redis.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- if .Values.commonLabels }}
{{ toYaml .Values.commonLabels }}
{{- end }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "redis.selectorLabels" -}}
app.kubernetes.io/name: {{ include "redis.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Master selector labels
*/}}
{{- define "redis.master.selectorLabels" -}}
{{ include "redis.selectorLabels" . }}
app.kubernetes.io/component: master
{{- end }}

{{/*
ServiceAccount name
*/}}
{{- define "redis.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "redis.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Master ServiceAccount name
*/}}
{{- define "redis.master.serviceAccountName" -}}
{{- if .Values.master.serviceAccount.create }}
{{- default (include "redis.master.fullname" .) .Values.master.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.master.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Redis image
*/}}
{{- define "redis.image" -}}
{{- $registry := .Values.global.imageRegistry | default .Values.image.registry -}}
{{- $repo := .Values.image.repository -}}
{{- $tag := .Values.image.tag | toString -}}
{{- if .Values.image.digest -}}
{{- printf "%s/%s@%s" $registry $repo .Values.image.digest -}}
{{- else -}}
{{- printf "%s/%s:%s" $registry $repo $tag -}}
{{- end }}
{{- end }}

{{/*
Metrics exporter image
*/}}
{{- define "redis.metrics.image" -}}
{{- $registry := .Values.global.imageRegistry | default .Values.metrics.image.registry -}}
{{- $repo := .Values.metrics.image.repository -}}
{{- $tag := .Values.metrics.image.tag | toString -}}
{{- if .Values.metrics.image.digest -}}
{{- printf "%s/%s@%s" $registry $repo .Values.metrics.image.digest -}}
{{- else -}}
{{- printf "%s/%s:%s" $registry $repo $tag -}}
{{- end }}
{{- end }}

{{/*
imagePullSecrets
*/}}
{{- define "redis.imagePullSecrets" -}}
{{- $secrets := concat (.Values.global.imagePullSecrets | default list) (.Values.image.pullSecrets | default list) -}}
{{- if $secrets }}
imagePullSecrets:
  {{- range $secrets }}
  - name: {{ . }}
  {{- end }}
{{- end }}
{{- end }}

{{/*
Affinity — use master.affinity if set, else global.affinity
*/}}
{{- define "redis.master.affinity" -}}
{{- if .Values.master.affinity }}
{{- toYaml .Values.master.affinity }}
{{- else if .Values.global.affinity }}
{{- toYaml .Values.global.affinity }}
{{- end }}
{{- end }}

{{/*
StorageClass
*/}}
{{- define "redis.master.storageClass" -}}
{{- if .Values.master.persistence.storageClass }}
{{- if eq "-" .Values.master.persistence.storageClass }}
storageClassName: ""
{{- else }}
storageClassName: {{ .Values.master.persistence.storageClass | quote }}
{{- end }}
{{- else if .Values.global.storageClass }}
storageClassName: {{ .Values.global.storageClass | quote }}
{{- end }}
{{- end }}

{{/*
Redis password — returns empty string if auth disabled
*/}}
{{- define "redis.password" -}}
{{- if .Values.auth.enabled -}}
{{- .Values.auth.password | default (.Values.global.redis.password | default "") -}}
{{- end -}}
{{- end }}

{{/*
Return true if auth is enabled and a password is set
*/}}
{{- define "redis.auth.enabled" -}}
{{- if and .Values.auth.enabled (or .Values.auth.password .Values.auth.existingSecret .Values.global.redis.password) -}}
true
{{- end -}}
{{- end }}
