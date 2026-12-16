-- UniDesk schema (MySQL). Weak password storage (reversible AES) is intentional for the lab.
CREATE TABLE IF NOT EXISTS users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  university_id VARCHAR(20) UNIQUE NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,          -- HEX(AES_ENCRYPT(pw,key)), intentionally reversible (decryption exercise)
  role ENUM('student','professor','chair') DEFAULT 'student'
);

CREATE TABLE IF NOT EXISTS project_submissions (
  submission_id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT NOT NULL,
  professor_id INT NOT NULL,
  project_title VARCHAR(150) NOT NULL,
  file_path VARCHAR(255) NOT NULL,
  grade VARCHAR(10) DEFAULT NULL,
  feedback TEXT,
  submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id) REFERENCES users(user_id),
  FOREIGN KEY (professor_id) REFERENCES users(user_id)
);

CREATE TABLE IF NOT EXISTS inquiries (
  inquiry_id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT NOT NULL,
  subject VARCHAR(150) NOT NULL,
  message TEXT NOT NULL,
  is_confidential BOOLEAN DEFAULT FALSE,
  status ENUM('open','answered') DEFAULT 'open',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id) REFERENCES users(user_id)
);

CREATE TABLE IF NOT EXISTS inquiry_replies (
  reply_id INT AUTO_INCREMENT PRIMARY KEY,
  inquiry_id INT NOT NULL,
  sender_id INT NOT NULL,
  reply_text TEXT NOT NULL,
  replied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (inquiry_id) REFERENCES inquiries(inquiry_id),
  FOREIGN KEY (sender_id) REFERENCES users(user_id)
);
