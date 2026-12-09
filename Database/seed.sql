-- Seed data for LR7 Cadet Agency
INSERT INTO app_role(name, description) VALUES
('admin','Полный доступ: пользователи, справочники, данные, документы, настройки'),
('manager','Работа с кандидатами, работодателями, вакансиями, договорами, трудоустройством, документами'),
('viewer','Только просмотр данных и документов');

-- Password for all seed users: password123
-- bcrypt hash generated via pgcrypto
INSERT INTO app_user(username,password_hash,full_name,role_id) VALUES
('admin', crypt('password123', gen_salt('bf')), 'Администратор системы', (SELECT id FROM app_role WHERE name='admin')),
('manager', crypt('password123', gen_salt('bf')), 'Менеджер агентства', (SELECT id FROM app_role WHERE name='manager')),
('viewer', crypt('password123', gen_salt('bf')), 'Наблюдатель', (SELECT id FROM app_role WHERE name='viewer'));

INSERT INTO city(name) VALUES ('Новосибирск'),('Москва'),('Санкт-Петербург'),('Екатеринбург'),('Казань');
INSERT INTO street(name) VALUES ('Ленина'),('Красный проспект'),('Советская'),('Сибирская'),('Большевистская');
INSERT INTO specialization(name) VALUES ('Программирование'),('Администрирование БД'),('Дизайн'),('Менеджмент'),('Маркетинг'),('Бухгалтерия'),('Аналитика данных'),('HR');
INSERT INTO vacancy_type(name) VALUES ('Информационные технологии'),('Финансы и бухгалтерия'),('Маркетинг и реклама'),('Управление персоналом'),('Производство и инженерия');
INSERT INTO profession(name) VALUES ('Программист'),('Аналитик'),('Дизайнер'),('Бухгалтер'),('HR-менеджер');
INSERT INTO position_ref(name) VALUES ('Инженер-программист'),('Системный аналитик'),('UI/UX дизайнер'),('Главный бухгалтер'),('Специалист по подбору персонала');
INSERT INTO qualification(name) VALUES ('Без категории'),('Младший специалист'),('Специалист'),('Ведущий специалист');
INSERT INTO department(name) VALUES ('Отдел разработки'),('Отдел аналитики'),('Отдел кадров'),('Бухгалтерия');
INSERT INTO event_type(name) VALUES ('Прием'),('Перевод'),('Увольнение');
INSERT INTO dismissal_reason(description) VALUES ('По собственному желанию'),('Сокращение штата'),('Окончание срока договора');
INSERT INTO university(name) VALUES ('НГТУ'),('НГУ');
INSERT INTO faculty(name, university_id) VALUES ('АВТФ',(SELECT id FROM university WHERE name='НГТУ')),('ФИТ',(SELECT id FROM university WHERE name='НГТУ'));
INSERT INTO specialty(name, faculty_id) VALUES ('Автоматизированные системы управления',(SELECT id FROM faculty WHERE name='АВТФ')),('Программная инженерия',(SELECT id FROM faculty WHERE name='ФИТ'));

INSERT INTO employer(company_name,inn,abbreviation,house_number,hr_phone,company_email,inspector_last_name,inspector_first_name,inspector_middle_name,ok_code,city_id,street_id) VALUES
('ТехноСофт','540112345678','ООО','12','+7(383)223-33-22','hr@technosoft.ru','Иванов','Иван','Иванович','ОК-01',1,1),
('Сибирский Цифровой Дом','540298765432','АО','45','+7(383)334-55-66','job@sibdigital.ru','Петрова','Анна','Сергеевна','ОК-02',1,2),
('АльфаФинанс','770123456799','ООО','8б','+7(495)111-22-33','career@alphafin.ru','Сидоров','Пётр','Алексеевич','ОК-03',2,3);

INSERT INTO candidate(last_name,first_name,middle_name,birth_date,gender,phone,email,work_experience,min_salary,status,registration_date,house_number,city_id,street_id,specialization_id) VALUES
('Смирнов','Алексей','Петрович','1992-05-14','Мужской','+7(913)111-22-33','alex.smirnov@mail.ru','Java/Python 4 года',90000,'основной','2026-01-10','14',1,1,1),
('Иванова','Мария','Ивановна','1995-08-22','Женский','+7(913)222-33-44','mariya.ivanova@gmail.com','PostgreSQL/MySQL 5 лет',110000,'основной','2026-01-15','25',1,2,2),
('Петров','Сергей','Васильевич','1988-12-03','Мужской','+7(903)333-44-55','petrov.sergey@yandex.ru','Figma/Photoshop 6 лет',75000,'устроенный','2026-01-20','8',2,3,3),
('Кузнецова','Екатерина','Александровна','1990-03-30','Женский','+7(923)444-55-66','kuznetsova@bk.ru','Scrum/Agile 4 года',120000,'основной','2026-02-01','12',3,4,4),
('Новикова','Юлия','Олеговна','1994-10-18','Женский','+7(999)000-11-22','novikova.j@bk.ru','HR 4 года',70000,'удаленный','2026-02-20','3',1,5,8);

INSERT INTO contract(contract_number,contract_year,contract_date,employer_id,fee_amount) VALUES
('1','2026','2026-01-05',1,50000),('2','2026','2026-01-10',2,45000),('3','2026','2026-02-01',3,60000);

INSERT INTO vacancy(employer_id,contract_id,vacancy_type_id,profession_id,position_id,workplaces_count,gender_restriction,age_restriction,education_restriction,experience_requirement,work_conditions,salary_level,is_active) VALUES
(1,1,1,1,1,2,'Нет','до 45 лет','Высшее','От 3 лет разработки','Офис/удаленно, ДМС',110000,true),
(2,2,1,2,2,1,'Нет','Без ограничений','Высшее','От 3 лет аналитики','Гибридный график',120000,true),
(3,3,2,4,4,1,'Нет','Без ограничений','Высшее экономическое','От 5 лет бухгалтерии','Полный день',130000,true);

INSERT INTO job_application(candidate_id,vacancy_id,application_date,desired_position,desired_salary,status) VALUES
(1,1,'2026-01-11','Инженер-программист',100000,'на рассмотрении'),
(2,2,'2026-01-16','Системный аналитик',115000,'на рассмотрении'),
(4,2,'2026-02-02','Руководитель проектов',125000,'на рассмотрении');

INSERT INTO receipt(receipt_number,receipt_year,payment_date,amount,candidate_id) VALUES
('1','2026','2026-01-10',1500,1),('2','2026','2026-01-15',1500,2),('3','2026','2026-02-01',1500,4);

INSERT INTO benefit_payment(candidate_id,amount,assigned_date) VALUES
(5,18000,'2026-03-01');

INSERT INTO employment(candidate_id,vacancy_id,contract_id,employment_date,fee_paid,note) VALUES
(3,3,3,'2026-02-15',true,'Кандидат принят работодателем');

INSERT INTO work_record(candidate_id,employer_id,position_id,profession_id,qualification_id,department_id,event_type_id,document_number,document_date,document_type,hire_date,work_place) VALUES
(3,3,4,4,3,4,1,'Т-1-001','2026-02-15','Приказ о приеме','2026-02-15','АльфаФинанс');

INSERT INTO archive_record(candidate_id,candidate_fio,transfer_date,transferred_by,reason) VALUES
(5,'Новикова Юлия Олеговна','2026-03-10','admin','Кандидат удален из активной базы');
