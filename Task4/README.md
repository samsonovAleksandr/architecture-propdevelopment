# Доступ к Kubernetes

Пилотный домен — ЖКУ, namespace `housing`. Группа в сертификате определяет полномочия. Для остальных доменов создаются отдельные группы и привязки в их namespace.

| Роль | Группа сотрудников | Полномочия в housing |
|---|---|---|
| viewer | housing-viewers · бизнес-аналитики ЖКУ | Просмотр Pod и Service |
| operator | housing-operators · инженеры эксплуатации ЖКУ | Просмотр, создание и изменение LimitRange для настройки лимитов ресурсов |
| secret-reader | housing-security-readers · специалист ИБ | Чтение только секрета partner-api по имени |

В PowerShell запустить `minikube start -p prop-sprint5 --driver=docker --cni=calico --keep-context`, затем по порядку выполнить три скрипта из этой папки с правами администратора учебного кластера. Для первого нужен OpenSSL. Он выдаёт три клиентских сертификата на сутки. Личные kubeconfig сохраняются в каталоге пользователя `prop-sprint5-users`.

Проверка с личным kubeconfig инженера:

```powershell
$cfg = "$env:USERPROFILE/prop-sprint5-users/housing-engineer.config"
kubectl --kubeconfig $cfg auth can-i create limitranges -n housing  # yes
kubectl --kubeconfig $cfg auth can-i get secrets -n housing        # no
kubectl --kubeconfig $cfg auth can-i create limitranges -n sales   # no
```
