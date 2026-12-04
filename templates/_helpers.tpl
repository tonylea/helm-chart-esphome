{{- define "esphome.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "esphome.labels" -}}
{{ include "esphome.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{- end }}

{{/* Without the chart's version, so a release that changes only the chart doesn't restart ESPHome. */}}
{{- define "esphome.podLabels" -}}
{{ include "esphome.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}

{{- define "esphome.image" -}}
ghcr.io/esphome/esphome:{{ .Values.image.tag | default .Chart.AppVersion }}
{{- end }}
