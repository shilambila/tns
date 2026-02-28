CREATE DATABASE IF NOT EXISTS mose CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mose;

SET NAMES utf8mb4;
SET time_zone = '+00:00';

-- ============================================================================
-- AUTO-CREATE TABLES (safe re-run using IF NOT EXISTS)
-- ============================================================================

CREATE TABLE IF NOT EXISTS auth_users (
  id CHAR(36) PRIMARY KEY,
  email VARCHAR(191) NOT NULL UNIQUE,
  phone VARCHAR(40) NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('superadmin','admin','treasurer','secretary','member','staff') NOT NULL DEFAULT 'member',
  account_status ENUM('active','inactive','suspended','pending') NOT NULL DEFAULT 'active',
  email_verified_at TIMESTAMP NULL,
  last_login_at TIMESTAMP NULL,
  failed_login_attempts INT NOT NULL DEFAULT 0,
  must_change_password TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS admin_approvals (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  admin_user_id CHAR(36) NOT NULL,
  approved_by_superadmin_id CHAR(36) NOT NULL,
  approval_status ENUM('approved','rejected') NOT NULL,
  notes VARCHAR(255) NULL,
  approved_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_admin_approvals_admin (admin_user_id),
  KEY idx_admin_approvals_superadmin (approved_by_superadmin_id),
  CONSTRAINT fk_admin_approvals_admin FOREIGN KEY (admin_user_id) REFERENCES auth_users(id) ON DELETE CASCADE,
  CONSTRAINT fk_admin_approvals_superadmin FOREIGN KEY (approved_by_superadmin_id) REFERENCES auth_users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS login_audit_logs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id CHAR(36) NOT NULL,
  login_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  logout_time TIMESTAMP NULL,
  login_status ENUM('success','failed') NOT NULL,
  ip_address VARCHAR(64) NULL,
  user_agent VARCHAR(255) NULL,
  failure_reason VARCHAR(255) NULL,
  PRIMARY KEY (id),
  KEY idx_login_logs_user (user_id),
  KEY idx_login_logs_time (login_time),
  CONSTRAINT fk_login_logs_user FOREIGN KEY (user_id) REFERENCES auth_users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS membership_registrations (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NULL,
  first_name VARCHAR(120) NOT NULL,
  last_name VARCHAR(120) NOT NULL,
  email VARCHAR(191) NOT NULL UNIQUE,
  phone VARCHAR(40) NOT NULL UNIQUE,
  alternative_phone VARCHAR(40) NULL,
  address VARCHAR(255) NOT NULL,
  city VARCHAR(120) NOT NULL,
  state VARCHAR(120) NOT NULL,
  zip_code VARCHAR(30) NOT NULL,
  country VARCHAR(120) NULL,
  sex VARCHAR(20) NULL,
  marital_status VARCHAR(30) NULL,
  membership_type VARCHAR(50) NOT NULL,
  registration_status VARCHAR(30) DEFAULT 'pending',
  payment_status VARCHAR(30) DEFAULT 'pending',
  maturity_status VARCHAR(30) DEFAULT 'probation',
  registration_date DATE NULL,
  probation_end_date DATE NULL,
  days_to_maturity INT NULL,
  tns_number VARCHAR(40) UNIQUE,
  id_number VARCHAR(40) UNIQUE,
  mpesa_payment_reference VARCHAR(100) NULL,
  profile_picture_url TEXT NULL,
  emergency_contact_name VARCHAR(120) NOT NULL,
  emergency_contact_phone VARCHAR(40) NOT NULL,
  spouse_name VARCHAR(120) NULL,
  spouse_phone VARCHAR(40) NULL,
  spouse_alt_phone VARCHAR(40) NULL,
  spouse_id_number VARCHAR(40) NULL,
  spouse_sex VARCHAR(20) NULL,
  spouse_area_of_residence VARCHAR(255) NULL,
  spouse_photo_url TEXT NULL,
  parent1_name VARCHAR(120) NULL,
  parent1_phone VARCHAR(40) NULL,
  parent1_alt_phone VARCHAR(40) NULL,
  parent1_id_number VARCHAR(40) NULL,
  parent1_area VARCHAR(255) NULL,
  parent2_name VARCHAR(120) NULL,
  parent2_phone VARCHAR(40) NULL,
  parent2_alt_phone VARCHAR(40) NULL,
  parent2_id_number VARCHAR(40) NULL,
  parent2_area VARCHAR(255) NULL,
  children_data JSON NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_membership_user FOREIGN KEY (user_id) REFERENCES auth_users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS member_balances (
  id CHAR(36) PRIMARY KEY,
  member_id CHAR(36) NOT NULL UNIQUE,
  total_contributions DECIMAL(14,2) NOT NULL DEFAULT 0,
  total_disbursements DECIMAL(14,2) NOT NULL DEFAULT 0,
  current_balance DECIMAL(14,2) NOT NULL DEFAULT 0,
  last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_balances_member FOREIGN KEY (member_id) REFERENCES membership_registrations(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS contributions (
  id CHAR(36) PRIMARY KEY,
  member_id CHAR(36) NOT NULL,
  amount DECIMAL(14,2) NOT NULL,
  contribution_type VARCHAR(50) NOT NULL DEFAULT 'monthly',
  status VARCHAR(30) NOT NULL DEFAULT 'pending',
  contribution_date DATE NOT NULL DEFAULT (CURRENT_DATE),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_contrib_member (member_id),
  CONSTRAINT fk_contrib_member FOREIGN KEY (member_id) REFERENCES membership_registrations(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS disbursements (
  id CHAR(36) PRIMARY KEY,
  member_id CHAR(36) NOT NULL,
  amount DECIMAL(14,2) NOT NULL,
  reason TEXT NULL,
  disbursement_type VARCHAR(60) NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'pending',
  approved_by VARCHAR(191) NULL,
  bereavement_form_url TEXT NULL,
  disbursement_date DATE NOT NULL DEFAULT (CURRENT_DATE),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_disb_member (member_id),
  CONSTRAINT fk_disb_member FOREIGN KEY (member_id) REFERENCES membership_registrations(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS disbursement_documents (
  id CHAR(36) PRIMARY KEY,
  disbursement_id CHAR(36) NOT NULL,
  filename VARCHAR(255) NOT NULL,
  file_type VARCHAR(120) NOT NULL,
  file_size BIGINT NOT NULL,
  file_data LONGTEXT NOT NULL,
  uploaded_by CHAR(36) NULL,
  uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_disb_doc FOREIGN KEY (disbursement_id) REFERENCES disbursements(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS monthly_expenses (
  id CHAR(36) PRIMARY KEY,
  category VARCHAR(100) NOT NULL,
  description TEXT NULL,
  amount DECIMAL(14,2) NOT NULL,
  expense_date DATE NOT NULL,
  payment_method VARCHAR(40) NULL,
  recorded_by CHAR(36) NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'approved',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS mpesa_payments (
  id CHAR(36) PRIMARY KEY,
  member_id CHAR(36) NULL,
  merchant_request_id VARCHAR(120) NULL,
  checkout_request_id VARCHAR(120) UNIQUE,
  amount DECIMAL(14,2) NOT NULL,
  phone_number VARCHAR(40) NOT NULL,
  account_reference VARCHAR(100) NULL,
  transaction_desc VARCHAR(255) NULL,
  mpesa_receipt_number VARCHAR(120) UNIQUE,
  transaction_date DATETIME NULL,
  result_code INT NULL,
  result_desc VARCHAR(255) NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'pending',
  raw_callback JSON NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_mpesa_member FOREIGN KEY (member_id) REFERENCES membership_registrations(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS documents (
  id CHAR(36) PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  content LONGTEXT NOT NULL,
  document_type VARCHAR(60) NOT NULL,
  template_category VARCHAR(60) NULL,
  recipient VARCHAR(191) NULL,
  meeting_date DATE NULL,
  tags JSON NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'draft',
  created_by CHAR(36) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_documents_created_by FOREIGN KEY (created_by) REFERENCES auth_users(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS tasks (
  id CHAR(36) PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  description TEXT NULL,
  task_type VARCHAR(60) NOT NULL,
  priority VARCHAR(20) DEFAULT 'medium',
  status VARCHAR(30) NOT NULL DEFAULT 'open',
  assigned_area VARCHAR(120) NULL,
  submitted_by CHAR(36) NOT NULL,
  submitted_to_role VARCHAR(60) NOT NULL,
  data JSON NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_tasks_submitted_by FOREIGN KEY (submitted_by) REFERENCES auth_users(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS staff_registrations (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NULL,
  first_name VARCHAR(120) NOT NULL,
  last_name VARCHAR(120) NOT NULL,
  email VARCHAR(191) NOT NULL UNIQUE,
  phone VARCHAR(40) NOT NULL UNIQUE,
  staff_role VARCHAR(60) NOT NULL,
  assigned_area VARCHAR(120) NULL,
  pending VARCHAR(10) DEFAULT 'true',
  portal_password VARCHAR(255) NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_staff_user FOREIGN KEY (user_id) REFERENCES auth_users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS profiles (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NOT NULL UNIQUE,
  first_name VARCHAR(120) NULL,
  last_name VARCHAR(120) NULL,
  phone VARCHAR(40) NULL,
  address VARCHAR(255) NULL,
  city VARCHAR(120) NULL,
  state VARCHAR(120) NULL,
  zip_code VARCHAR(30) NULL,
  emergency_contact_name VARCHAR(120) NULL,
  emergency_contact_phone VARCHAR(40) NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_profiles_user FOREIGN KEY (user_id) REFERENCES auth_users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS contact_submissions (
  id CHAR(36) PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(191) NOT NULL,
  subject VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  phone VARCHAR(40) NULL,
  status VARCHAR(30) DEFAULT 'new',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================================
-- SUPERADMIN CONTROL: ONLY APPROVED ADMINS CAN BE ACTIVATED
-- ============================================================================

DROP TRIGGER IF EXISTS trg_auth_users_admin_approval_check;
DELIMITER $$
CREATE TRIGGER trg_auth_users_admin_approval_check
BEFORE UPDATE ON auth_users
FOR EACH ROW
BEGIN
  IF NEW.role = 'admin' AND NEW.account_status = 'active' THEN
    IF (SELECT COUNT(*) FROM admin_approvals a WHERE a.admin_user_id = NEW.id AND a.approval_status = 'approved') = 0 THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Admin must be approved by superadmin before activation';
    END IF;
  END IF;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS approve_admin_user;
DELIMITER $$
CREATE PROCEDURE approve_admin_user(
  IN p_superadmin_id CHAR(36),
  IN p_admin_user_id CHAR(36),
  IN p_notes VARCHAR(255)
)
BEGIN
  DECLARE superadmin_count INT DEFAULT 0;

  SELECT COUNT(*) INTO superadmin_count
  FROM auth_users
  WHERE id = p_superadmin_id
    AND role = 'superadmin'
    AND account_status = 'active';

  IF superadmin_count = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only active superadmin can approve admin';
  END IF;

  INSERT INTO admin_approvals (admin_user_id, approved_by_superadmin_id, approval_status, notes)
  VALUES (p_admin_user_id, p_superadmin_id, 'approved', p_notes);

  UPDATE auth_users
  SET account_status = 'active', updated_at = CURRENT_TIMESTAMP
  WHERE id = p_admin_user_id AND role = 'admin';
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_contrib_ai;
DROP TRIGGER IF EXISTS trg_disb_ai;
DROP TRIGGER IF EXISTS trg_member_bi;
DELIMITER $$
CREATE TRIGGER trg_contrib_ai AFTER INSERT ON contributions FOR EACH ROW
BEGIN
  INSERT INTO member_balances (id, member_id, total_contributions, total_disbursements, current_balance)
  VALUES (UUID(), NEW.member_id, NEW.amount, 0, NEW.amount)
  ON DUPLICATE KEY UPDATE
    total_contributions = total_contributions + NEW.amount,
    current_balance = (total_contributions + NEW.amount) - total_disbursements,
    last_updated = CURRENT_TIMESTAMP;
END$$

CREATE TRIGGER trg_disb_ai AFTER INSERT ON disbursements FOR EACH ROW
BEGIN
  INSERT INTO member_balances (id, member_id, total_contributions, total_disbursements, current_balance)
  VALUES (UUID(), NEW.member_id, 0, NEW.amount, -NEW.amount)
  ON DUPLICATE KEY UPDATE
    total_disbursements = total_disbursements + NEW.amount,
    current_balance = total_contributions - (total_disbursements + NEW.amount),
    last_updated = CURRENT_TIMESTAMP;
END$$

CREATE TRIGGER trg_member_bi BEFORE INSERT ON membership_registrations FOR EACH ROW
BEGIN
  IF NEW.registration_date IS NULL THEN SET NEW.registration_date = CURRENT_DATE; END IF;
  IF NEW.probation_end_date IS NULL THEN SET NEW.probation_end_date = DATE_ADD(NEW.registration_date, INTERVAL 6 MONTH); END IF;
  IF NEW.days_to_maturity IS NULL THEN SET NEW.days_to_maturity = DATEDIFF(NEW.probation_end_date, CURRENT_DATE); END IF;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS update_maturity_status;
DELIMITER $$
CREATE PROCEDURE update_maturity_status()
BEGIN
  UPDATE membership_registrations
  SET days_to_maturity = DATEDIFF(probation_end_date, CURRENT_DATE),
      maturity_status = CASE WHEN DATEDIFF(probation_end_date, CURRENT_DATE) <= 0 THEN 'matured' ELSE 'probation' END,
      updated_at = CURRENT_TIMESTAMP
  WHERE probation_end_date IS NOT NULL;
END$$
DELIMITER ;

CREATE OR REPLACE VIEW v_member_financial_summary AS
SELECT m.id AS member_id,
       m.tns_number,
       CONCAT(m.first_name, ' ', m.last_name) AS full_name,
       COALESCE(b.total_contributions,0) AS total_contributions,
       COALESCE(b.total_disbursements,0) AS total_disbursements,
       COALESCE(b.current_balance,0) AS current_balance
FROM membership_registrations m
LEFT JOIN member_balances b ON b.member_id = m.id;

CREATE OR REPLACE VIEW v_pending_admin_approvals AS
SELECT u.id, u.email, u.phone, u.role, u.account_status, u.created_at
FROM auth_users u
LEFT JOIN admin_approvals a ON a.admin_user_id = u.id AND a.approval_status = 'approved'
WHERE u.role = 'admin' AND a.id IS NULL;

-- ============================================================================
-- SAMPLE DATA + LOGINS (superadmin and all roles)
-- Password hashes are placeholders, replace with real bcrypt/argon2 hashes.
-- ============================================================================

INSERT IGNORE INTO auth_users (id, email, phone, password_hash, role, account_status, must_change_password)
VALUES
('11111111-1111-1111-1111-111111111111','superadmin@mose.local','+254700000001','$2b$12$REPLACE_SUPERADMIN_HASH','superadmin','active',1),
('22222222-2222-2222-2222-222222222222','admin@mose.local','+254700000002','$2b$12$REPLACE_ADMIN_HASH','admin','pending',1),
('33333333-3333-3333-3333-333333333333','treasurer@mose.local','+254700000003','$2b$12$REPLACE_TREASURER_HASH','treasurer','active',1),
('44444444-4444-4444-4444-444444444444','secretary@mose.local','+254700000004','$2b$12$REPLACE_SECRETARY_HASH','secretary','active',1),
('55555555-5555-5555-5555-555555555555','staff@mose.local','+254700000005','$2b$12$REPLACE_STAFF_HASH','staff','active',1),
('66666666-6666-6666-6666-666666666666','member@mose.local','+254700000006','$2b$12$REPLACE_MEMBER_HASH','member','active',1);

INSERT IGNORE INTO staff_registrations (id, user_id, first_name, last_name, email, phone, staff_role, assigned_area, pending, portal_password)
VALUES
(UUID(),'11111111-1111-1111-1111-111111111111','System','Superadmin','superadmin@mose.local','+254700000001','superadmin','HQ','false',NULL),
(UUID(),'22222222-2222-2222-2222-222222222222','Main','Admin','admin@mose.local','+254700000002','admin','HQ','true',NULL),
(UUID(),'33333333-3333-3333-3333-333333333333','Finance','Treasurer','treasurer@mose.local','+254700000003','treasurer','Finance','false',NULL),
(UUID(),'44444444-4444-4444-4444-444444444444','Office','Secretary','secretary@mose.local','+254700000004','secretary','Office','false',NULL),
(UUID(),'55555555-5555-5555-5555-555555555555','Field','Staff','staff@mose.local','+254700000005','staff','Field','false',NULL);

INSERT IGNORE INTO membership_registrations (
  id, user_id, first_name, last_name, email, phone, address, city, state, zip_code,
  membership_type, registration_status, payment_status, maturity_status,
  emergency_contact_name, emergency_contact_phone, tns_number, id_number
) VALUES (
  '77777777-7777-7777-7777-777777777777','66666666-6666-6666-6666-666666666666','Sample','Member','member@mose.local','+254700000006',
  'Sample Address','Nairobi','Nairobi County','00100','individual','approved','paid','probation',
  'Emergency Contact','+254711111111','TNS-00001','12345678'
);

INSERT IGNORE INTO contributions (id, member_id, amount, contribution_type, status, contribution_date)
VALUES ('88888888-8888-8888-8888-888888888888','77777777-7777-7777-7777-777777777777',1500.00,'monthly','confirmed',CURRENT_DATE);

INSERT IGNORE INTO disbursements (id, member_id, amount, reason, disbursement_type, status, approved_by, disbursement_date)
VALUES ('99999999-9999-9999-9999-999999999999','77777777-7777-7777-7777-777777777777',500.00,'Sample support','emergency','approved','superadmin@mose.local',CURRENT_DATE);

-- Example approval action (run when needed):
-- CALL approve_admin_user('11111111-1111-1111-1111-111111111111','22222222-2222-2222-2222-222222222222','Approved by superadmin');
