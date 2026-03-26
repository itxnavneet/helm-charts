{{/*
Expand the name of the chart.
*/}}
{{- define "postgresql.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "postgresql.fullname" -}}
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
{{- define "postgresql.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Namespace
*/}}
{{- define "postgresql.namespace" -}}
{{- default .Release.Namespace .Values.namespaceOverride }}
{{- end }}

{{/*
Primary StatefulSet name
*/}}
{{- define "postgresql.primary.fullname" -}}
{{- printf "%s-primary" (include "postgresql.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Headless service name
*/}}
{{- define "postgresql.primary.headless.fullname" -}}
{{- printf "%s-primary-headless" (include "postgresql.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Metrics service name
*/}}
{{- define "postgresql.metrics.fullname" -}}
{{- printf "%s-metrics" (include "postgresql.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "postgresql.labels" -}}
helm.sh/chart: {{ include "postgresql.chart" . }}
{{ include "postgresql.selectorLabels" . }}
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
{{- define "postgresql.selectorLabels" -}}
app.kubernetes.io/name: {{ include "postgresql.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Primary selector labels
*/}}
{{- define "postgresql.primary.selectorLabels" -}}
{{ include "postgresql.selectorLabels" . }}
app.kubernetes.io/component: primary
{{- end }}

{{/*
ServiceAccount name
*/}}
{{- define "postgresql.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "postgresql.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Secret name
*/}}
{{- define "postgresql.secretName" -}}
{{- if .Values.auth.existingSecret }}
{{- .Values.auth.existingSecret }}
{{- else if .Values.global.postgresql.auth.existingSecret }}
{{- .Values.global.postgresql.auth.existingSecret }}
{{- else }}
{{- include "postgresql.fullname" . }}
{{- end }}
{{- end }}

{{/*
Postgres admin password — global overrides local
*/}}
{{- define "postgresql.postgresPassword" -}}
{{- .Values.global.postgresql.auth.postgresPassword | default .Values.auth.postgresPassword }}
{{- end }}

{{/*
Postgres username — global overrides local
*/}}
{{- define "postgresql.username" -}}
{{- .Values.global.postgresql.auth.username | default .Values.auth.username }}
{{- end }}

{{/*
Postgres user password — global overrides local
*/}}
{{- define "postgresql.password" -}}
{{- .Values.global.postgresql.auth.password | default .Values.auth.password }}
{{- end }}

{{/*
Postgres database — global overrides local
*/}}
{{- define "postgresql.database" -}}
{{- .Values.global.postgresql.auth.database | default .Values.auth.database }}
{{- end }}

{{/*
PostgreSQL service port
*/}}
{{- define "postgresql.service.port" -}}
{{- .Values.global.postgresql.service.ports.postgresql | default .Values.primary.service.ports.postgresql }}
{{- end }}

{{/*
PostgreSQL image
*/}}
{{- define "postgresql.image" -}}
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
{{- define "postgresql.metrics.image" -}}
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
{{- define "postgresql.imagePullSecrets" -}}
{{- $secrets := concat (.Values.global.imagePullSecrets | default list) (.Values.image.pullSecrets | default list) -}}
{{- if $secrets }}
imagePullSecrets:
  {{- range $secrets }}
  - name: {{ . }}
  {{- end }}
{{- end }}
{{- end }}

{{/*
Affinity — use primary.affinity if set, else global.affinity
*/}}
{{- define "postgresql.primary.affinity" -}}
{{- if .Values.primary.affinity }}
{{- toYaml .Values.primary.affinity }}
{{- else if .Values.global.affinity }}
{{- toYaml .Values.global.affinity }}
{{- end }}
{{- end }}

{{/*
StorageClass
*/}}
{{- define "postgresql.primary.storageClass" -}}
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

{{/*
Return true if a secret should be created
*/}}
{{- define "postgresql.createSecret" -}}
{{- if and (not .Values.auth.existingSecret) (not .Values.global.postgresql.auth.existingSecret) -}}
true
{{- end -}}
{{- end }}
