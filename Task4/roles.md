# Роли Kubernetes

Все права действуют в пространстве имён `housing` (ЖКУ).

| Роль | Права роли | Группы пользователей |
| --- | --- | --- |
| `viewer` | Просмотр Pod и Service (`get`, `list`, `watch`). | Бизнес-аналитики ЖКУ — `housing-viewers`. |
| `operator` | Просмотр, создание и изменение LimitRange (`get`, `list`, `watch`, `create`, `update`, `patch`). | Инженеры эксплуатации ЖКУ — `housing-operators`. |
| `secret-reader` | Чтение только секрета `partner-api` по имени (`get`). | Специалист по ИБ — `housing-security-readers`. |
