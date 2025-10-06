-- =====================================================================================
-- OSHapp Test Data Script for Many-to-Many Role Management
-- =====================================================================================

-- -------------------------------------------------------------------------------------
-- Section 1: Roles
-- Insert base roles. Using ON CONFLICT to prevent errors on subsequent runs.
-- -------------------------------------------------------------------------------------
INSERT INTO roles (name) VALUES ('ROLE_ADMIN'), ('ROLE_HR'), ('ROLE_NURSE'), ('ROLE_DOCTOR'), ('ROLE_EMPLOYEE')
ON CONFLICT (name) DO NOTHING;

-- -------------------------------------------------------------------------------------
-- Section 2: Users
-- Insert users without the old 'role' column. Password for all is 'password'.
-- -------------------------------------------------------------------------------------
-- Admin User
INSERT INTO users (email, password, active, created_at) VALUES
('admin@oshapp.ma', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true, NOW())
ON CONFLICT (email) DO NOTHING;

-- HR Users
INSERT INTO users (email, password, active, created_at) VALUES
('rh1@company.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true, NOW()),
('rh2@company.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true, NOW())
ON CONFLICT (email) DO NOTHING;

-- Nurse Users
INSERT INTO users (email, password, active, created_at) VALUES
('nurse1@company.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true, NOW()),
('nurse2@company.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true, NOW())
ON CONFLICT (email) DO NOTHING;

-- Doctor Users
INSERT INTO users (email, password, active, created_at) VALUES
('doctor1@company.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true, NOW()),
('doctor2@company.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true, NOW())
ON CONFLICT (email) DO NOTHING;

-- Employee Users (Managers & Staff)
INSERT INTO users (email, password, active, created_at) VALUES
('manager1@company.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true, NOW()),
('manager2@company.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true, NOW()),
('employee1@company.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true, NOW()),
('employee2@company.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true, NOW()),
('employee3@company.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', true, NOW())
ON CONFLICT (email) DO NOTHING;

-- -------------------------------------------------------------------------------------
-- Section 3: User-Role Assignments
-- Populate the user_roles join table.
-- -------------------------------------------------------------------------------------
INSERT INTO user_roles (user_id, role_id) SELECT (SELECT id FROM users WHERE email = 'admin@oshapp.ma'), (SELECT id FROM roles WHERE name = 'ROLE_ADMIN') WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE user_id = (SELECT id FROM users WHERE email = 'admin@oshapp.ma') AND role_id = (SELECT id FROM roles WHERE name = 'ROLE_ADMIN'));
INSERT INTO user_roles (user_id, role_id) SELECT (SELECT id FROM users WHERE email = 'rh1@company.com'), (SELECT id FROM roles WHERE name = 'ROLE_HR') WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE user_id = (SELECT id FROM users WHERE email = 'rh1@company.com'));
INSERT INTO user_roles (user_id, role_id) SELECT (SELECT id FROM users WHERE email = 'rh2@company.com'), (SELECT id FROM roles WHERE name = 'ROLE_HR') WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE user_id = (SELECT id FROM users WHERE email = 'rh2@company.com'));
INSERT INTO user_roles (user_id, role_id) SELECT (SELECT id FROM users WHERE email = 'nurse1@company.com'), (SELECT id FROM roles WHERE name = 'ROLE_NURSE') WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE user_id = (SELECT id FROM users WHERE email = 'nurse1@company.com'));
INSERT INTO user_roles (user_id, role_id) SELECT (SELECT id FROM users WHERE email = 'nurse2@company.com'), (SELECT id FROM roles WHERE name = 'ROLE_NURSE') WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE user_id = (SELECT id FROM users WHERE email = 'nurse2@company.com'));
INSERT INTO user_roles (user_id, role_id) SELECT (SELECT id FROM users WHERE email = 'doctor1@company.com'), (SELECT id FROM roles WHERE name = 'ROLE_DOCTOR') WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE user_id = (SELECT id FROM users WHERE email = 'doctor1@company.com'));
INSERT INTO user_roles (user_id, role_id) SELECT (SELECT id FROM users WHERE email = 'doctor2@company.com'), (SELECT id FROM roles WHERE name = 'ROLE_DOCTOR') WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE user_id = (SELECT id FROM users WHERE email = 'doctor2@company.com'));
INSERT INTO user_roles (user_id, role_id) SELECT (SELECT id FROM users WHERE email = 'manager1@company.com'), (SELECT id FROM roles WHERE name = 'ROLE_EMPLOYEE') WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE user_id = (SELECT id FROM users WHERE email = 'manager1@company.com'));
INSERT INTO user_roles (user_id, role_id) SELECT (SELECT id FROM users WHERE email = 'manager2@company.com'), (SELECT id FROM roles WHERE name = 'ROLE_EMPLOYEE') WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE user_id = (SELECT id FROM users WHERE email = 'manager2@company.com'));
INSERT INTO user_roles (user_id, role_id) SELECT (SELECT id FROM users WHERE email = 'employee1@company.com'), (SELECT id FROM roles WHERE name = 'ROLE_EMPLOYEE') WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE user_id = (SELECT id FROM users WHERE email = 'employee1@company.com'));
INSERT INTO user_roles (user_id, role_id) SELECT (SELECT id FROM users WHERE email = 'employee2@company.com'), (SELECT id FROM roles WHERE name = 'ROLE_EMPLOYEE') WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE user_id = (SELECT id FROM users WHERE email = 'employee2@company.com'));
INSERT INTO user_roles (user_id, role_id) SELECT (SELECT id FROM users WHERE email = 'employee3@company.com'), (SELECT id FROM roles WHERE name = 'ROLE_EMPLOYEE') WHERE NOT EXISTS (SELECT 1 FROM user_roles WHERE user_id = (SELECT id FROM users WHERE email = 'employee3@company.com'));

-- -------------------------------------------------------------------------------------
-- Section 4: Employees, Appointments, Settings, and Audits (Data remains the same)
-- -------------------------------------------------------------------------------------

-- Employee Hierarchy
INSERT INTO employee (first_name, last_name, email, phone_number, position, department, employee_id, hire_date, user_id, manager1_id, manager2_id)
VALUES
    ('Jean', 'Dupont', 'manager1@company.com', '0123456789', 'Chef de Service', 'Production', 'EMP001', '2020-01-15', (SELECT id FROM users WHERE email = 'manager1@company.com'), NULL, NULL),
    ('Marie', 'Martin', 'manager2@company.com', '0123456790', 'Directeur', 'Production', 'EMP002', '2019-06-01', (SELECT id FROM users WHERE email = 'manager2@company.com'), (SELECT id FROM employee WHERE email = 'manager1@company.com'), NULL),
    ('Pierre', 'Durand', 'employee1@company.com', '0123456791', 'Ouvrier', 'Production', 'EMP003', '2021-03-10', (SELECT id FROM users WHERE email = 'employee1@company.com'), (SELECT id FROM employee WHERE email = 'manager1@company.com'), (SELECT id FROM employee WHERE email = 'manager2@company.com')),
    ('Sophie', 'Leroy', 'employee2@company.com', '0123456792', 'Technicien', 'Maintenance', 'EMP004', '2021-07-20', (SELECT id FROM users WHERE email = 'employee2@company.com'), (SELECT id FROM employee WHERE email = 'manager1@company.com'), (SELECT id FROM employee WHERE email = 'manager2@company.com')),
    ('Lucas', 'Moreau', 'employee3@company.com', '0123456793', 'Opérateur', 'Production', 'EMP005', '2022-01-05', (SELECT id FROM users WHERE email = 'employee3@company.com'), (SELECT id FROM employee WHERE email = 'manager1@company.com'), (SELECT id FROM employee WHERE email = 'manager2@company.com'))
ON CONFLICT (email) DO NOTHING;

-- Appointments
INSERT INTO appointment (employee_id, nurse_id, doctor_id, type, status, appointment_date, reason, notes, location, created_by, created_at, updated_at)
VALUES
    ((SELECT id FROM employee WHERE email = 'employee1@company.com'), (SELECT id FROM users WHERE email = 'nurse1@company.com'), (SELECT id FROM users WHERE email = 'doctor1@company.com'), 'SPONTANEE', 'DEMANDE', NOW() + INTERVAL '2 days', 'Visite médicale spontanée', 'Demande urgente', 'Infirmerie - Bâtiment A', 'employee1@company.com', NOW(), NOW()),
    ((SELECT id FROM employee WHERE email = 'employee2@company.com'), (SELECT id FROM users WHERE email = 'nurse1@company.com'), (SELECT id FROM users WHERE email = 'doctor1@company.com'), 'PERIODIQUE', 'PROPOSE', NOW() + INTERVAL '3 days', 'Visite périodique', 'Créneau proposé par l''infirmier', 'Infirmerie - Bâtiment A', 'nurse1@company.com', NOW(), NOW()),
    ((SELECT id FROM employee WHERE email = 'employee3@company.com'), (SELECT id FROM users WHERE email = 'nurse2@company.com'), (SELECT id FROM users WHERE email = 'doctor2@company.com'), 'EMBAUCHE', 'CONFIRME', NOW() + INTERVAL '5 days', 'Visite d''embauche', 'Rendez-vous confirmé', 'Infirmerie - Bâtiment B', 'employee3@company.com', NOW(), NOW());

-- Default Application Settings
INSERT INTO setting (setting_key, setting_value) VALUES
('notifications.email.enabled', 'true'),
('notifications.sms.enabled', 'false'),
('security.session.timeout.minutes', '30'),
('system.maintenance.mode', 'false')
ON CONFLICT (setting_key) DO UPDATE SET setting_value = EXCLUDED.setting_value;

-- Sample Audit Logs
INSERT INTO audit_log (username, action, details, timestamp) VALUES
('admin@oshapp.ma', 'USER_LOGIN_SUCCESS', 'User logged in successfully from IP 192.168.1.10', NOW() - INTERVAL '1 hour'),
('rh1@company.com', 'APPOINTMENT_CREATE', 'Created a new appointment for employee EMP003', NOW() - INTERVAL '45 minutes'),
('doctor1@company.com', 'MEDICAL_RECORD_UPDATE', 'Updated medical record for employee EMP003', NOW() - INTERVAL '30 minutes'),
('admin@oshapp.ma', 'SETTINGS_UPDATE', 'Updated system setting: security.session.timeout.minutes to 60', NOW() - INTERVAL '15 minutes');