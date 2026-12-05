# C4 · Контейнеры PropDevelopment

Сплошные линии показывают действующие связи, пунктир — новые. Базы и приложения сгруппированы по доменам.

```mermaid
flowchart TB
  buyer([Клиент]) --> web
  resident([Собственник]) --> mobile
  manager([Менеджер]) --> crm
  analyst([Аналитик BI]) --> dwh
  accountant([Бухгалтер]) --> fin
  subgraph pd[PropDevelopment]
    subgraph sale[Продажи]
      web["Витрина продаж · React"] --> estate["client-mart-estate-app · каталог"]
      web --> mart["client-mart-app · сделки"]
      web --> tour["client-tour-app · туры"]
      web --> crm["client-crm-app · карточки клиентов"]
      crm -->|Каталог · Kafka| mart & tour
      estate --> edb[(БД объектов · PostgreSQL)]
      mart --> mdb[(БД сделок · PostgreSQL)]
      tour --> tdb[(БД туров · PostgreSQL)]
      crm --> cdb[(CRM · MSSQL)]
    end
    subgraph housing[ЖКУ]
      mobile["Приложение собственника · iOS / Android"] -->|REST / WS| core["tenant-core-app · услуги и проверка прав"]
      mobile --> hcrm["CRM собственников"]
      core --> hcrm
      core --> hdb[(tenant-core-db · PostgreSQL)]
      hcrm --> hcdb[(crm-tenant-db · PostgreSQL)]
      core -.->|Команда с областью доступа| adapter["Новый адаптер умного дома · API"]
      adapter -.->|Проверенное событие| core
    end
    web & mobile --> auth["Keycloak · вход клиентов"]
    auth --> adb[(БД аутентификации · PostgreSQL)]
    crm & hcrm --> ad["AD · сотрудники"]
    subgraph finance[Финансы]
      fin["accountant-service-1 · учёт"] --> fdb[(БД учёта)]
      fin --> fad["AD · финансы"]
    end
    subgraph data[Данные]
      dwh["Greenplum · аналитика"] --> s3[(S3 · хранение)]
    end
    edb & mdb & cdb & hdb & hcdb -->|CDC| dwh
    dwh --> ad
  end
  mart -->|СМЭВ / SOAP| state["Госорганы"]
  core --> utilities["Поставщики ЖКУ"]
  core --> payment["Платёжная система"]
  adapter -.->|HTTPS · команды и разрешения| platform["Платформа партнёра"]
  platform -.->|HTTPS · события| adapter
  platform <-.-> door["Домофон"]
  platform <-.-> gate["Шлагбаум"]
```
