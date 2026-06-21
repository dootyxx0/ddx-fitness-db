-- Города
INSERT INTO cities (name, region) VALUES
('Санкт-Петербург', 'Северо-Западный ФО'),
('Москва', 'Центральный ФО'),
('Казань', 'Приволжский ФО');

-- Фитнес-клубы сети
INSERT INTO clubs (city_id, name, address, phone, email, opened_at, is_active) VALUES
(1, 'DDX Петроградская', 'г. Санкт-Петербург, Большой пр. П.С., 15', '+78121234567', 'petrogradskaya@ddx-fitness.ru', '2022-03-01', TRUE),
(1, 'DDX Московский', 'г. Санкт-Петербург, Московский пр., 100', '+78121234568', 'moskovsky@ddx-fitness.ru', '2023-06-15', TRUE),
(2, 'DDX Сити', 'г. Москва, Пресненская наб., 6', '+74951234567', 'city@ddx-fitness.ru', '2021-11-20', TRUE);

-- Сотрудники клубов
INSERT INTO staff (club_id, last_name, first_name, middle_name, position, hire_date, phone, email, status) VALUES
(1, 'Громов', 'Артём', 'Сергеевич', 'Тренер', '2022-04-01', '+79101112233', 'gromov@ddx-fitness.ru', 'active'),
(1, 'Левина', 'Ксения', 'Андреевна', 'Администратор', '2022-05-10', '+79102223344', 'levina@ddx-fitness.ru', 'active'),
(2, 'Дроздов', 'Павел', 'Игоревич', 'Тренер', '2023-07-01', '+79103334455', 'drozdov@ddx-fitness.ru', 'active'),
(3, 'Антонова', 'Виктория', 'Олеговна', 'Старший тренер', '2021-12-01', '+79104445566', 'antonova@ddx-fitness.ru', 'active');

-- Типы абонементов (тарифы)
INSERT INTO membership_type (name, description, duration_months, price_rub, visit_limit) VALUES
('Базовый месяц', 'Доступ в тренажёрный зал без ограничения визитов', 1, 3500.00, NULL),
('Безлимит квартал', 'Безлимитный доступ ко всем клубам сети на 3 месяца', 3, 9000.00, NULL),
('Старт 8 визитов', 'Ограниченный пакет из 8 посещений', 1, 2400.00, 8),
('Годовой безлимит', 'Безлимитный доступ на 12 месяцев со скидкой', 12, 30000.00, NULL);

-- Клиенты
INSERT INTO clients (last_name, first_name, middle_name, birth_date, gender, phone, email, reg_date) VALUES
('Сергеева', 'Полина', 'Андреевна', '1997-02-14', 'F', '+79201112233', 'sergeeva@mail.ru', '2026-01-15'),
('Тарасов', 'Никита', 'Олегович', '1990-08-30', 'M', '+79202223344', 'tarasov@mail.ru', '2025-11-02'),
('Михайлова', 'Дарья', 'Викторовна', '2001-05-19', 'F', '+79203334455', NULL, '2026-02-20'),
('Воробьёв', 'Степан', 'Дмитриевич', '1985-12-03', 'M', '+79204445566', 'vorobyov@mail.ru', '2026-03-05');

-- Абонементы клиентов
INSERT INTO memberships (client_id, club_id, membership_type_id, start_date, end_date, status) VALUES
(1, 1, 2, '2026-04-01', '2026-06-30', 'active'),
(2, 1, 4, '2025-11-05', '2026-11-04', 'active'),
(3, 2, 3, '2026-02-20', '2026-03-20', 'expired'),
(4, 3, 1, '2026-06-01', '2026-06-30', 'active');

-- Персональные тренировки
INSERT INTO trainings (membership_id, trainer_id, start_time, end_time, training_type, comment) VALUES
(1, 1, '2026-04-10 18:00:00', '2026-04-10 19:00:00', 'Силовая', 'Работа над верхом тела'),
(2, 1, '2026-05-15 17:00:00', '2026-05-15 18:00:00', 'Функциональная', NULL),
(4, 4, '2026-06-10 09:00:00', '2026-06-10 10:00:00', 'Кардио', 'Первая вводная тренировка');

-- Групповые занятия
INSERT INTO group_classes (membership_id, trainer_id, club_id, class_name, start_time, end_time, comment) VALUES
(1, 1, 1, 'Йога', '2026-04-12 19:00:00', '2026-04-12 20:00:00', NULL),
(2, 3, 2, 'Cycling', '2026-05-20 20:00:00', '2026-05-20 21:00:00', 'Группа заполнена');

-- Посещения клуба
INSERT INTO visits (membership_id, club_id, check_in_time, check_out_time) VALUES
(1, 1, '2026-04-10 17:45:00', '2026-04-10 19:15:00'),
(1, 1, '2026-04-12 18:50:00', '2026-04-12 20:10:00'),
(2, 1, '2026-05-15 16:45:00', '2026-05-15 18:15:00'),
(4, 3, '2026-06-10 08:45:00', NULL);

-- Платежи
INSERT INTO payments (membership_id, client_id, payment_date, amount_rub, method, status, comment) VALUES
(1, 1, '2026-03-30 14:00:00', 9000.00, 'card', 'completed', NULL),
(2, 2, '2025-11-04 10:30:00', 30000.00, 'online', 'completed', 'Оплата годового абонемента'),
(3, 3, '2026-02-19 12:00:00', 2400.00, 'cash', 'completed', NULL),
(4, 4, '2026-05-30 16:00:00', 3500.00, 'card', 'completed', NULL);
