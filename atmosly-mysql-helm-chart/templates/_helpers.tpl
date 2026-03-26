{{/*
Expand the name of the chart.
*/}}
{{- define "mysql.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "mysql.fullname" -}}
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
Create chart name and version as used by the chart label.
*/}}
{{- define "mysql.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Resolve namespace
*/}}
{{- define "mysql.namespace" -}}
{{- default .Release.Namespace .Values.namespaceOverride }}
{{- end }}

{{/*
Primary StatefulSet / Service name
*/}}
{{- define "mysql.primary.fullname" -}}
{{- printf "%s-primary" (include "mysql.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Headless service name for StatefulSet
*/}}
{{- define "mysql.primary.headless.fullname" -}}
{{- printf "%s-primary-headless" (include "mysql.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "mysql.labels" -}}
helm.sh/chart: {{ include "mysql.chart" . }}
{{ include "mysql.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- if .Values.commonLabels }}
{{ toYaml .Values.commonLabels }}
{{- end }}
{{- end }}

{{/*
Selector labels (shared)
*/}}
{{- define "mysql.selectorLabels" -}}
app.kubernetes.io/name: {{ include "mysql.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Primary selector labels
*/}}
{{- define "mysql.primary.selectorLabels" -}}
{{ include "mysql.selectorLabels" . }}
app.kubernetes.io/component: primary
{{- end }}

{{/*
ServiceAccount name
*/}}
{{- define "mysql.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "mysql.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Secret name (existing or generated)
*/}}
{{- define "mysql.secretName" -}}
{{- if .Values.auth.existingSecret }}
{{- .Values.auth.existingSecret }}
{{- else }}
{{- include "mysql.fullname" . }}
{{- end }}
{{- end }}

{{/*
Return true if we should create the Secret
*/}}
{{- define "mysql.createSecret" -}}
{{- if empty .Values.auth.existingSecret -}}
true
{{- end }}
{{- end }}

{{/*
MySQL image (respects global registry override)
*/}}
{{- define "mysql.image" -}}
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
Metrics exporter image (respects global registry override)
*/}}
{{- define "mysql.metrics.image" -}}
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
imagePullSecrets block (merged global + image-level)
*/}}
{{- define "mysql.imagePullSecrets" -}}
{{- $secrets := concat (.Values.global.imagePullSecrets | default list) (.Values.image.pullSecrets | default list) -}}
{{- if $secrets }}
imagePullSecrets:
  {{- range $secrets }}
  - name: {{ . }}
  {{- end }}
{{- end }}
{{- end }}

{{/*
Affinity — use primary.affinity if set, otherwise fall back to global.affinity
*/}}
{{- define "mysql.primary.affinity" -}}
{{- if .Values.primary.affinity }}
{{- toYaml .Values.primary.affinity }}
{{- else if .Values.global.affinity }}
{{- toYaml .Values.global.affinity }}
{{- end }}
{{- end }}

{{/*
StorageClass — use primary.persistence.storageClass if set, else global.storageClass
*/}}
{{- define "mysql.primary.storageClass" -}}
{{- if .Values.primary.persistence.storageClass }}
{{- if eq "-" .Values.primary.persistence.storageClass }}
storageClassName: ""
{{- else }}
storageClassName: {{ .Values.primary.persistence.storageClass | quote }}
{{- end }}
{{- else if .Values.global.storageClass }}
storageClassName: {{ .Values.global.storageClass | quote }}
{{- end }}
{{- end }}
