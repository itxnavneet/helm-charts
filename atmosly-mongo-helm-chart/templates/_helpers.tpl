{{/*
Expand the name of the chart.
*/}}
{{- define "mongodb.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "mongodb.fullname" -}}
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
{{- define "mongodb.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Namespace
*/}}
{{- define "mongodb.namespace" -}}
{{- .Values.namespaceOverride | default .Values.global.namespaceOverride | default .Release.Namespace }}
{{- end }}

{{/*
Standalone StatefulSet name
*/}}
{{- define "mongodb.standalone.fullname" -}}
{{- printf "%s" (include "mongodb.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Headless service name
*/}}
{{- define "mongodb.headless.fullname" -}}
{{- printf "%s-headless" (include "mongodb.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Metrics service name
*/}}
{{- define "mongodb.metrics.fullname" -}}
{{- printf "%s-metrics" (include "mongodb.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "mongodb.labels" -}}
helm.sh/chart: {{ include "mongodb.chart" . }}
{{ include "mongodb.selectorLabels" . }}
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
{{- define "mongodb.selectorLabels" -}}
app.kubernetes.io/name: {{ include "mongodb.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Standalone selector labels
*/}}
{{- define "mongodb.standalone.selectorLabels" -}}
{{ include "mongodb.selectorLabels" . }}
app.kubernetes.io/component: mongodb
{{- end }}

{{/*
ServiceAccount name
*/}}
{{- define "mongodb.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "mongodb.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Secret name
*/}}
{{- define "mongodb.secretName" -}}
{{- if .Values.auth.existingSecret }}
{{- .Values.auth.existingSecret }}
{{- else }}
{{- include "mongodb.fullname" . }}
{{- end }}
{{- end }}

{{/*
Return true if a secret should be created
*/}}
{{- define "mongodb.createSecret" -}}
{{- if not .Values.auth.existingSecret -}}
true
{{- end -}}
{{- end }}

{{/*
MongoDB image
*/}}
{{- define "mongodb.image" -}}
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
{{- define "mongodb.metrics.image" -}}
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
{{- define "mongodb.imagePullSecrets" -}}
{{- $secrets := concat (.Values.global.imagePullSecrets | default list) (.Values.image.pullSecrets | default list) -}}
{{- if $secrets }}
imagePullSecrets:
  {{- range $secrets }}
  - name: {{ . }}
  {{- end }}
{{- end }}
{{- end }}

{{/*
Affinity — use .Values.affinity if set, else global.affinity
*/}}
{{- define "mongodb.affinity" -}}
{{- if .Values.affinity }}
{{- toYaml .Values.affinity }}
{{- else if .Values.global.affinity }}
{{- toYaml .Values.global.affinity }}
{{- end }}
{{- end }}

{{/*
StorageClass
*/}}
{{- define "mongodb.storageClass" -}}
{{- if .Values.persistence.storageClass }}
{{- if eq "-" .Values.persistence.storageClass }}
storageClassName: ""
{{- else }}
storageClassName: {{ .Values.persistence.storageClass | quote }}
{{- end }}
{{- else if .Values.global.storageClass }}
storageClassName: {{ .Values.global.storageClass | quote }}
{{- end }}
{{- end }}

{{/*
MongoDB connection URI for metrics exporter
*/}}
{{- define "mongodb.metrics.uri" -}}
{{- if .Values.auth.enabled -}}
mongodb://$(MONGODB_ROOT_USER):$(MONGODB_ROOT_PASSWORD)@localhost:{{ .Values.containerPorts.mongodb }}/admin
{{- else -}}
mongodb://localhost:{{ .Values.containerPorts.mongodb }}/admin
{{- end -}}
{{- end }}
