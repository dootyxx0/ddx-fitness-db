-- Таблица с городами
CREATE TABLE cities (
	city_id serial primary key,
	name varchar(100) not null,
	region varchar(100)
);

-- Таблица с фитнес-клубами сети
CREATE TABLE clubs (
    club_id serial primary key,
    city_id int not null,
    name varchar(150) not null,
    address varchar(255) not null,
    phone varchar(20),
    email varchar(150),
    opened_at date,
    is_active boolean not null default true,

    CONSTRAINT fk_club_city FOREIGN KEY (city_id) REFERENCES cities(city_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    -- Проверка телефона и почты
    CONSTRAINT chk_club_phone_format
        CHECK (phone IS NULL OR phone ~ '^\+7[0-9]{10}$'),
    CONSTRAINT chk_club_email_format
        CHECK (email IS NULL OR email ~ '^[A-Za-z0-9.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

-- Таблица с сотрудниками клубов
CREATE TABLE staff (
    staff_id serial primary key,
    club_id int not null,
    last_name varchar(100) not null,
    first_name varchar(100) not null,
    middle_name varchar(100),
    position varchar(100) not null, -- тренер, администратор и т.п.
    hire_date date not null,
    phone varchar(20),
    email varchar(150),
    status varchar(20) not null default 'active',

    CONSTRAINT fk_staff_club
        FOREIGN KEY (club_id) REFERENCES clubs(club_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    -- Проверка статуса активности сотрудника
    CONSTRAINT chk_staff_status
        CHECK (status IN ('active', 'on_leave', 'fired')),

    -- Проверка телефона, почты, срока трудоустройства
    CONSTRAINT chk_staff_phone_format
        CHECK (phone IS NULL OR phone ~ '^\+7[0-9]{10}$'),
    CONSTRAINT chk_staff_email_format
        CHECK (email IS NULL OR email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT chk_staff_hire_date
        CHECK (hire_date <= CURRENT_DATE)
);

-- Таблица типов абонементов (тарифы) сети
CREATE TABLE membership_type (
    membership_type_id serial primary key,
    name varchar(100) not null unique,
    description text,
    duration_months int not null,
    price_rub numeric(10,2) not null,
    visit_limit int, -- NULL = безлимит

    CONSTRAINT chk_membership_duration
        CHECK (duration_months > 0),
    CONSTRAINT chk_membership_price
        CHECK (price_rub > 0),
    CONSTRAINT chk_membership_visit_limit
        CHECK (visit_limit IS NULL OR visit_limit > 0)
);

-- Таблица клиентов
CREATE TABLE clients (
    client_id serial primary key,
    last_name varchar(100) not null,
    first_name varchar(100) not null,
    middle_name varchar(100),
    birth_date date not null,
    gender char(1) not null,
    phone varchar(20) not null,
    email varchar(150),
    reg_date date not null default current_date,

    CONSTRAINT chk_client_gender
        CHECK (gender IN ('M', 'F')),
    CONSTRAINT chk_client_phone_format
        CHECK (phone ~ '^\+7[0-9]{10}$'),
    CONSTRAINT chk_client_email_format
        CHECK (email IS NULL OR email ~ '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

-- Таблица приобретаемых конкретных абонементов клиентами
CREATE TABLE memberships (
    membership_id serial primary key,
    client_id int not null,
    club_id int not null,
    membership_type_id int not null,
    start_date date not null,
    end_date date not null,
    status varchar(20) not null default 'active',

    CONSTRAINT fk_membership_client
        FOREIGN KEY (client_id) REFERENCES clients(client_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_membership_club
        FOREIGN KEY (club_id) REFERENCES clubs(club_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_membership_type
        FOREIGN KEY (membership_type_id) REFERENCES membership_type(membership_type_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    -- Ограничение по дате окончания, которая должна быть >= даты начала
    CONSTRAINT chk_membership_dates
        CHECK (end_date >= start_date),

    -- Проверка статуса активности
    CONSTRAINT chk_membership_status
        CHECK (status IN ('active', 'frozen', 'expired', 'cancelled'))
);

-- Таблица тренировки (персональные занятия)
CREATE TABLE trainings (
    training_id serial primary key,
    membership_id int not null,
    trainer_id int not null, -- staff_id тренера
    start_time timestamp not null,
    end_time timestamp not null,
    training_type varchar(100) not null, -- силовая, кардио и т.п.
    comment text,

    CONSTRAINT fk_training_membership
        FOREIGN KEY (membership_id) REFERENCES memberships(membership_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_training_trainer
        FOREIGN KEY (trainer_id) REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT chk_training_times
        CHECK (end_time > start_time)
);

-- Таблица групповые занятия (записи на тренировки)
CREATE TABLE group_classes (
    group_class_id serial primary key,
    membership_id int not null, -- клиент, который посетил занятие
    trainer_id int not null, -- тренер, ведущий занятие
    club_id int not null,
    class_name varchar(100) not null, -- название группы: йога, и т.д.
    start_time timestamp not null,
    end_time timestamp not null,
    comment text,

    CONSTRAINT fk_group_class_membership
        FOREIGN KEY (membership_id) REFERENCES memberships(membership_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_group_class_trainer
        FOREIGN KEY (trainer_id) REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_group_class_club
        FOREIGN KEY (club_id) REFERENCES clubs(club_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT chk_group_class_times
        CHECK (end_time > start_time)
);

-- Таблица посещений клуба
CREATE TABLE visits (
    visit_id serial primary key,
    membership_id int not null,
    club_id int not null,
    check_in_time timestamp not null,
    check_out_time timestamp, -- может быть NULL, если клиент ещё внутри

    CONSTRAINT fk_visit_membership
        FOREIGN KEY (membership_id) REFERENCES memberships(membership_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_visit_club
        FOREIGN KEY (club_id) REFERENCES clubs(club_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Таблица регистрирующая платежи по абонементам
CREATE TABLE payments (
    payment_id serial primary key,
    membership_id int not null,
    client_id int not null,
    payment_date timestamp not null default current_timestamp,
    amount_rub numeric(10,2) not null,
    method varchar(20) not null, -- cash, card, online
    status varchar(20) not null default 'completed',
    comment text,

    CONSTRAINT fk_payment_membership
        FOREIGN KEY (membership_id) REFERENCES memberships(membership_id),
    CONSTRAINT fk_payment_client
        FOREIGN KEY (client_id) REFERENCES clients(client_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,

    CONSTRAINT chk_payment_amount
        CHECK (amount_rub > 0),
    CONSTRAINT chk_payment_method
        CHECK (method IN ('cash', 'card', 'online')),
    CONSTRAINT chk_payment_status
        CHECK (status IN ('completed', 'pending', 'cancelled'))
);
