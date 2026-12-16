-- Lab seed data. Passwords stored as MD5 (intentional). All accounts are lab-only.
-- Roster: 10 students (user_id 1-10), 5 professors (11-15), 2 chairs (16-17).
-- Insert order is deterministic so the foreign keys below (student_id / professor_id)
-- map to known user_ids. Students are inserted first so student1 stays user_id 1
-- (the row the ' OR 1=1 -- login bypass returns).
INSERT INTO users (university_id, full_name, email, password, role) VALUES
 -- students (user_id 1-10)
 ('S1001','Student One',    'student1@unidesk.local',  MD5('Password1'),  'student'),
 ('S1002','Student Two',    'student2@unidesk.local',  MD5('summer2024'), 'student'),
 ('S1003','Student Three',  'student3@unidesk.local',  MD5('autumn2024'), 'student'),
 ('S1004','Student Four',   'student4@unidesk.local',  MD5('winter2024'), 'student'),
 ('S1005','Student Five',   'student5@unidesk.local',  MD5('spring2024'), 'student'),
 ('S1006','Student Six',    'student6@unidesk.local',  MD5('hunter2'),    'student'),
 ('S1007','Student Seven',  'student7@unidesk.local',  MD5('autumn2023'), 'student'),
 ('S1008','Student Eight',  'student8@unidesk.local',  MD5('football'),   'student'),
 ('S1009','Student Nine',   'student9@unidesk.local',  MD5('letmein'),    'student'),
 ('S1010','Student Ten',    'student10@unidesk.local', MD5('trustno1'),   'student'),
 -- professors (user_id 11-15)
 ('P2001','Professor Prof',  'prof@unidesk.local',  MD5('Teach!123'),   'professor'),
 ('P2002','Professor Two',   'prof2@unidesk.local', MD5('Grade!2024'),  'professor'),
 ('P2003','Professor Three', 'prof3@unidesk.local', MD5('Research99'),  'professor'),
 ('P2004','Professor Four',  'prof4@unidesk.local', MD5('Tenure2023'),  'professor'),
 ('P2005','Professor Five',  'prof5@unidesk.local', MD5('Lectures1'),   'professor'),
 -- chairs (user_id 16-17)
 ('C3001','Chair Chair',    'chair@unidesk.local',  MD5('chairboss'),   'chair'),
 ('C3002','Chair Two',      'chair2@unidesk.local', MD5('deanlist22'),  'chair');

-- project_submissions: student_id -> users, professor_id -> users.
-- submission_id 2 (Secure Web Apps, pending) is the one the grade round-trip test targets.
INSERT INTO project_submissions (student_id, professor_id, project_title, file_path, grade, feedback) VALUES
 (1, 11, 'Intro to Networks', 'uploads/projects/sample1.pdf', 'B+', 'Good baseline, expand the analysis.'),
 (1, 11, 'Secure Web Apps',   'uploads/projects/sample2.pdf', NULL, NULL),
 (3, 11, 'Database Security', 'uploads/projects/sample1.pdf', NULL, NULL);

-- Two CONFIDENTIAL inquiries (student 2 and student 4) are the IDOR targets.
-- inquiry_id 1 is Student Two's confidential exam-deferral request.
INSERT INTO inquiries (student_id, subject, message, is_confidential, status) VALUES
 (2, 'Confidential: exam deferral',      'I need to defer my exam for medical reasons (private).', TRUE,  'open'),
 (1, 'Course equivalence question',      'Can CS201 transfer as credit?',                          FALSE, 'open'),
 (3, 'Grade appeal',                      'I would like to appeal my CS101 grade.',                 FALSE, 'open'),
 (4, 'Confidential: scholarship status',  'Please keep my scholarship details private.',            TRUE,  'open');
