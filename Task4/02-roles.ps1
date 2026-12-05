@'
apiVersion: v1
kind: Namespace
metadata:
  name: housing
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: viewer
  namespace: housing
rules:
  - apiGroups: [""]
    resources: [pods, services]
    verbs: [get, list, watch]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: operator
  namespace: housing
rules:
  - apiGroups: [""]
    resources: [limitranges]
    verbs: [get, list, watch, create, update, patch]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: secret-reader
  namespace: housing
rules:
  - apiGroups: [""]
    resources: [secrets]
    verbs: [get]
    resourceNames: [partner-api]
'@ | kubectl --context prop-sprint5 apply -f -
if ($LASTEXITCODE) { throw 'Ошибка применения манифеста' }
