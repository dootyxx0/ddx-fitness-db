# Информационная система сети фитнес-клубов DDX

Учебный проект по курсу «Базы данных» (ИТМО, факультет ФТМИ).
Анализ предметной области и модель данных для системы интерактивных видеоинструкций к тренажёрам в сети фитнес-клубов премиум-класса.

## О компании

DDX — динамично развивающаяся сеть фитнес-клубов премиум-класса в России, стремящаяся предоставить клиентам передовой технологичный опыт тренировок.

**Цели и задачи организации:**
- повышение безопасности и эффективности тренировок;
- снижение нагрузки на тренерский состав;
- увеличение вовлечённости и лояльности клиентов;
- укрепление технологического имиджа на рынке Санкт-Петербурга.

**Прикладная система:** мобильное приложение DDX со сканером QR-кодов для доступа к видеоинструкциям и интерактивной картой тренажёров с указанием задействованных мышц.

## Анализ предметной области

**Проблемы, решаемые проектом:**
- незнание клиентами правильной техники выполнения упражнений;
- дефицит внимания тренеров в часы пик;
- низкая вовлечённость клиентов из-за отсутствия интерактивности;
- неэффективность статических табличек на тренажёрах;
- сложность ориентации новичков в зале.

**Заинтересованные стороны:**

| Кто | Роль | Влияние на проект |
|---|---|---|
| Посетитель клуба | Конечный пользователь | Высокое — удовлетворённость определяет успех проекта |
| Фитнес-тренер | Эксперт / внутренний пользователь | Высокое — создаёт и проверяет контент |
| Менеджер клуба | Бизнес-пользователь / спонсор | Высокое — формирует бизнес-требования |
| IT-отдел DDX | Разработчик / интегратор | Высокое — техническая реализация и поддержка |
| Маркетинговый отдел | Промоутер | Среднее — продвижение и аналитика |

Полная версия отчёта с детальным разбором требований — [docs/report.pdf](docs/report.pdf).

## Структура базы данных

База данных охватывает операционный контур сети: клубы, сотрудников, клиентов, абонементы и тренировки.

- `cities` — справочник городов присутствия сети
- `clubs` — фитнес-клубы сети
- `staff` — сотрудники клубов (тренеры, администраторы)
- `membership_type` — типы абонементов (тарифы)
- `clients` — клиенты сети
- `memberships` — приобретённые клиентами абонементы
- `trainings` — персональные тренировки
- `group_classes` — групповые занятия
- `visits` — посещения клуба
- `payments` — платежи по абонементам

### Концептуальная модель

```mermaid
erDiagram
    CITIES ||--o{ CLUBS : located_in
    CLUBS ||--o{ STAFF : employs
    CLUBS ||--o{ MEMBERSHIPS : sold_at
    CLIENTS ||--o{ MEMBERSHIPS : purchases
    MEMBERSHIP_TYPE ||--o{ MEMBERSHIPS : defines
    MEMBERSHIPS ||--o{ TRAININGS : includes
    STAFF ||--o{ TRAININGS : conducts
    MEMBERSHIPS ||--o{ GROUP_CLASSES : attends
    STAFF ||--o{ GROUP_CLASSES : leads
    CLUBS ||--o{ GROUP_CLASSES : hosts
    MEMBERSHIPS ||--o{ VISITS : tracks
    MEMBERSHIPS ||--o{ PAYMENTS : paid_through
    CLIENTS ||--o{ PAYMENTS : makes

    CITIES {
        serial city_id PK
        varchar name
        varchar region
    }
    CLUBS {
        serial club_id PK
        int city_id FK
        varchar name
        varchar address
        boolean is_active
    }
    STAFF {
        serial staff_id PK
        int club_id FK
        varchar position
        varchar status
    }
    MEMBERSHIP_TYPE {
        serial membership_type_id PK
        varchar name
        numeric price_rub
        int visit_limit
    }
    CLIENTS {
        serial client_id PK
        varchar last_name
        varchar first_name
        char gender
        varchar phone
    }
    MEMBERSHIPS {
        serial membership_id PK
        int client_id FK
        int club_id FK
        int membership_type_id FK
        date start_date
        date end_date
        varchar status
    }
    TRAININGS {
        serial training_id PK
        int membership_id FK
        int trainer_id FK
        timestamp start_time
        timestamp end_time
    }
    GROUP_CLASSES {
        serial group_class_id PK
        int membership_id FK
        int trainer_id FK
        int club_id FK
        varchar class_name
    }
    VISITS {
        serial visit_id PK
        int membership_id FK
        int club_id FK
        timestamp check_in_time
    }
    PAYMENTS {
        serial payment_id PK
        int membership_id FK
        int client_id FK
        numeric amount_rub
        varchar status
    }
```

## Технические решения

Проект сделан на этапе освоения базового проектирования реляционной модели — акцент сделан на анализе предметной области и корректности ограничений целостности:

- **внешние ключи** с явно заданным поведением при обновлении/удалении (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`/`CASCADE`) в зависимости от смысла связи;
- **CHECK-constraints** на формат телефона и email через регулярные выражения, на корректность диапазонов дат (`end_date >= start_date`), на допустимые значения статусов и перечислимых полей;
- **значения по умолчанию** для полей даты регистрации, статуса активности, времени платежа.

## Структура репозитория

```
ddx-fitness-db/
├── docs/
│   └── report.pdf         — отчёт с анализом предметной области и требованиями
└── sql/
    ├── 01_ddl.sql          — создание таблиц и ограничений целостности
    └── 02_data.sql         — тестовые данные
```

## Запуск проекта

```bash
createdb ddx_db

psql -d ddx_db -f sql/01_ddl.sql
psql -d ddx_db -f sql/02_data.sql
```

Все скрипты протестированы на PostgreSQL 16.

## Стек

PostgreSQL · DBeaver

## Автор

Семён Казанцев, ИТМО, ФТМИ, факультет «Бизнес-информатика»
