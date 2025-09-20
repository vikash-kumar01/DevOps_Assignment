{{- define "ha-sample.name" -}}
{{ .Chart.Name }}
{{- end }}

{{- define "ha-sample.fullname" -}}
{{ include "ha-sample.name" . }}-{{ .Release.Name }}
{{- end }}

{{- define "ha-sample.labels" -}}
app.kubernetes.io/name: {{ include "ha-sample.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end }}

