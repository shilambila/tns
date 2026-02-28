-- MySQL table for storing disbursement document files directly in DB

CREATE TABLE IF NOT EXISTS disbursement_documents (
  id CHAR(36) NOT NULL PRIMARY KEY,
  disbursement_id CHAR(36) NOT NULL,
  filename VARCHAR(255) NOT NULL,
  file_type VARCHAR(120) NOT NULL,
  file_size BIGINT NOT NULL,
  file_data LONGTEXT NOT NULL,
  uploaded_by CHAR(36) NULL,
  uploaded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_disb_docs_disbursement_id (disbursement_id),
  CONSTRAINT fk_disb_docs_disbursement
    FOREIGN KEY (disbursement_id) REFERENCES disbursements(id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Optional helper query
SELECT id, disbursement_id, filename, file_type, file_size, uploaded_at
FROM disbursement_documents
ORDER BY uploaded_at DESC;
