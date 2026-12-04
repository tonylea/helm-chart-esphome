{{- define "esphome.labels" -}}
app.kubernetes.io/name: esphome
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "esphome.image" -}}
ghcr.io/esphome/esphome:{{ .Values.image.tag | default .Chart.AppVersion }}
{{- end }}
