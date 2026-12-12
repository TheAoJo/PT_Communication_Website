-- Lab seed data. Passwords stored as MD5 (intentional). All accounts are lab-only.
INSERT INTO users (university_id, full_name, email, password, role) VALUES
 ('S1001','Student One','student1@unidesk.local', MD5('Password1'), 'student'),
 ('S1002','Student Two','student2@unidesk.local', MD5('summer2024'), 'student'),
 ('P2001','Professor Prof','prof@unidesk.local',  MD5('Teach!123'),  'professor'),
 ('C3001','Chair Chair','chair@unidesk.local',    MD5('chairboss'),  'chair');

-- user_id mapping: 1=S1001, 2=S1002, 3=P2001, 4=C3001
INSERT INTO project_submissions (student_id, professor_id, project_title, file_path, grade, feedback) VALUES
 (1, 3, 'Intro to Networks', 'uploads/projects/sample1.pdf', 'B+', 'Good baseline, expand the analysis.'),
 (1, 3, 'Secure Web Apps',   'uploads/projects/sample2.pdf', NULL, NULL);

-- inquiry_id 1 is Student Two's CONFIDENTIAL inquiry -> the IDOR target
INSERT INTO inquiries (student_id, subject, message, is_confidential, status) VALUES
 (2, 'Confidential: exam deferral', 'I need to defer my exam for medical reasons (private).', TRUE, 'open'),
 (1, 'Course equivalence question', 'Can CS201 transfer as credit?', FALSE, 'open');
