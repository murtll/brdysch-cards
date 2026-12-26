{{- define "brdysch-cards.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "brdysch-cards.fullname" -}}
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

{{- define "brdysch-cards.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "brdysch-cards.labels" -}}
helm.sh/chart: {{ include "brdysch-cards.chart" . }}
{{ include "brdysch-cards.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "brdysch-cards.selectorLabels" -}}
app.kubernetes.io/name: {{ include "brdysch-cards.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "brdysch-cards.serverName" -}}
{{- printf "%s-server" (include "brdysch-cards.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "brdysch-cards.clientName" -}}
{{- printf "%s-client" (include "brdysch-cards.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "brdysch-cards.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "brdysch-cards.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{- define "brdysch-cards.managedDbSecret" -}}
{{- if and (not .Values.database.url) (not .Values.database.existingSecret) (not .Values.database.passwordSecret) .Values.database.password }}true{{- end }}
{{- end }}

{{- define "brdysch-cards.dbPasswordSecretName" -}}
{{- default (printf "%s-database" (include "brdysch-cards.fullname" .)) .Values.database.passwordSecret }}
{{- end }}

{{- define "brdysch-cards.databaseUrl" -}}
{{- $auth := "$(DATABASE_USER)" -}}
{{- if or .Values.database.password .Values.database.passwordSecret -}}
{{- $auth = "$(DATABASE_USER):$(DATABASE_PASSWORD)" -}}
{{- end -}}
{{- $url := printf "postgres://%s@%s:%v/%s" $auth .Values.database.host .Values.database.port .Values.database.name -}}
{{- with .Values.database.sslMode -}}
{{- $url = printf "%s?sslmode=%s" $url . -}}
{{- end -}}
{{- $url -}}
{{- end }}
