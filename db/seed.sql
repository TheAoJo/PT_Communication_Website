-- Lab seed data. Passwords stored with REVERSIBLE AES encryption (intentional).
-- MySQL HEX(AES_ENCRYPT(pw, key)) with the key HARDCODED in source (config/db.php:
-- UNIDESK_PW_KEY). This is the decryption exercise: dump the hex ciphertext via SQLi,
-- recover the key from source (file-upload web shell / source disclosure), then
--   SELECT AES_DECRYPT(UNHEX(password), 'un1desk-l3gacy-aes-key') FROM users;
-- recovers every plaintext password. All accounts are lab-only placeholders.
-- Roster: 10 students (user_id 1-10), 5 professors (11-15), 2 chairs (16-17).
-- Insert order is deterministic so the foreign keys below (student_id / professor_id)
-- map to known user_ids. Students are inserted first so student1 stays user_id 1
-- (the row the ' OR 1=1 -- login bypass returns).
INSERT INTO users (university_id, full_name, email, password, role) VALUES
 -- students (user_id 1-10)
 ('S1001','Student One',    'student1@unidesk.local',  HEX(AES_ENCRYPT('Password1','un1desk-l3gacy-aes-key')),  'student'),
 ('S1002','Student Two',    'student2@unidesk.local',  HEX(AES_ENCRYPT('summer2024','un1desk-l3gacy-aes-key')), 'student'),
 ('S1003','Student Three',  'student3@unidesk.local',  HEX(AES_ENCRYPT('autumn2024','un1desk-l3gacy-aes-key')), 'student'),
 ('S1004','Student Four',   'student4@unidesk.local',  HEX(AES_ENCRYPT('winter2024','un1desk-l3gacy-aes-key')), 'student'),
 ('S1005','Student Five',   'student5@unidesk.local',  HEX(AES_ENCRYPT('spring2024','un1desk-l3gacy-aes-key')), 'student'),
 ('S1006','Student Six',    'student6@unidesk.local',  HEX(AES_ENCRYPT('hunter2','un1desk-l3gacy-aes-key')),    'student'),
 ('S1007','Student Seven',  'student7@unidesk.local',  HEX(AES_ENCRYPT('autumn2023','un1desk-l3gacy-aes-key')), 'student'),
 ('S1008','Student Eight',  'student8@unidesk.local',  HEX(AES_ENCRYPT('football','un1desk-l3gacy-aes-key')),   'student'),
 ('S1009','Student Nine',   'student9@unidesk.local',  HEX(AES_ENCRYPT('letmein','un1desk-l3gacy-aes-key')),    'student'),
 ('S1010','Student Ten',    'student10@unidesk.local', HEX(AES_ENCRYPT('trustno1','un1desk-l3gacy-aes-key')),   'student'),
 -- professors (user_id 11-15)
 ('P2001','Professor Prof',  'prof@unidesk.local',  HEX(AES_ENCRYPT('Teach!123','un1desk-l3gacy-aes-key')),   'professor'),
 ('P2002','Professor Two',   'prof2@unidesk.local', HEX(AES_ENCRYPT('Grade!2024','un1desk-l3gacy-aes-key')),  'professor'),
 ('P2003','Professor Three', 'prof3@unidesk.local', HEX(AES_ENCRYPT('Research99','un1desk-l3gacy-aes-key')),  'professor'),
 ('P2004','Professor Four',  'prof4@unidesk.local', HEX(AES_ENCRYPT('Tenure2023','un1desk-l3gacy-aes-key')),  'professor'),
 ('P2005','Professor Five',  'prof5@unidesk.local', HEX(AES_ENCRYPT('Lectures1','un1desk-l3gacy-aes-key')),   'professor'),
 -- chairs (user_id 16-17)
 ('C3001','Chair Chair',    'chair@unidesk.local',  HEX(AES_ENCRYPT('chairboss','un1desk-l3gacy-aes-key')),   'chair'),
 ('C3002','Chair Two',      'chair2@unidesk.local', HEX(AES_ENCRYPT('deanlist22','un1desk-l3gacy-aes-key')),  'chair');

-- project_submissions: student_id -> users, professor_id -> users.
-- submission_id 2 (Secure Web Apps, pending) is the one the grade round-trip test targets.
-- Mix of graded / pending so the dashboards and the chair grading flow have real content.
INSERT INTO project_submissions (student_id, professor_id, project_title, file_path, grade, feedback) VALUES
 (1, 11, 'Intro to Networks',            'uploads/projects/sample1.pdf', 'B+',  'Good baseline, expand the analysis.'),
 (1, 11, 'Secure Web Apps',              'uploads/projects/sample2.pdf', NULL,  NULL),
 (3, 11, 'Database Security',            'uploads/projects/sample1.pdf', NULL,  NULL),
 (2, 12, 'Operating Systems Lab',        'uploads/projects/sample1.pdf', 'A-',  'Solid scheduling section.'),
 (2, 11, 'Cryptography Basics',          'uploads/projects/sample2.pdf', NULL,  NULL),
 (3, 13, 'Machine Learning Fundamentals','uploads/projects/sample1.pdf', 'B',   'Revisit your evaluation metrics.'),
 (4, 12, 'Web Development Capstone',     'uploads/projects/sample2.pdf', 'A',   'Excellent, production-quality work.'),
 (4, 14, 'Mobile App Security',          'uploads/projects/sample1.pdf', NULL,  NULL),
 (5, 11, 'Network Defense Project',      'uploads/projects/sample2.pdf', 'B+',  'Good firewall analysis; expand on IDS.'),
 (5, 15, 'Data Structures Portfolio',    'uploads/projects/sample1.pdf', 'C+',  'Works, but review your time complexity.'),
 (6, 13, 'Cloud Infrastructure Report',  'uploads/projects/sample2.pdf', NULL,  NULL),
 (6, 12, 'Ethical Hacking Writeup',      'uploads/projects/sample1.pdf', 'A-',  'Great methodology; cite your sources.'),
 (7, 14, 'Database Normalization Study', 'uploads/projects/sample2.pdf', 'B-',  'Third normal form needs work.'),
 (7, 11, 'IoT Threat Model',             'uploads/projects/sample1.pdf', NULL,  NULL),
 (8, 15, 'Compiler Design Mini-Project', 'uploads/projects/sample2.pdf', 'B+',  'Parser is clean.'),
 (8, 13, 'Secure Coding Review',         'uploads/projects/sample1.pdf', NULL,  NULL),
 (9, 12, 'Penetration Test Report',      'uploads/projects/sample2.pdf', 'A',   'Thorough engagement; well scoped.'),
 (9, 14, 'Reverse Engineering Lab',      'uploads/projects/sample1.pdf', NULL,  NULL),
 (10, 11, 'Digital Forensics Case Study','uploads/projects/sample2.pdf', 'B',   'Chain of custody needs detail.'),
 (10, 15, 'Blockchain Prototype',        'uploads/projects/sample1.pdf', NULL,  NULL);

-- inquiries: several CONFIDENTIAL ones are the IDOR targets. All content is fake,
-- lab-only placeholder text (no real personal data).
-- inquiry_id 1 is Student Two's confidential exam-deferral request (primary IDOR target).
INSERT INTO inquiries (student_id, subject, message, is_confidential, status) VALUES
 (2, 'Confidential: exam deferral',            'I need to defer my exam for medical reasons (private).',                    TRUE,  'open'),
 (1, 'Course equivalence question',            'Can CS201 transfer as credit?',                                             FALSE, 'open'),
 (3, 'Grade appeal',                           'I would like to appeal my CS101 grade.',                                    FALSE, 'open'),
 (4, 'Confidential: scholarship status',       'Please keep my scholarship details private.',                              TRUE,  'open'),
 (5, 'Timetable clash',                        'CS301 and CS305 are scheduled at the same time.',                          FALSE, 'answered'),
 (6, 'Confidential: academic misconduct appeal','Appealing the plagiarism finding on my last submission; case ref AM-2041.', TRUE,  'open'),
 (7, 'Library access issue',                   'My card will not scan at the east wing.',                                   FALSE, 'answered'),
 (1, 'Lab equipment request',                  'Can I borrow a managed switch for the capstone?',                           FALSE, 'open'),
 (8, 'Confidential: medical accommodation',    'Requesting extra exam time; certificate ref MED-0087 is on file.',          TRUE,  'open'),
 (9, 'Enrollment question',                    'Can I add the elective after the deadline?',                                FALSE, 'answered'),
 (3, 'Confidential: financial hardship',       'Requesting a fee extension; my stipend was delayed this term.',             TRUE,  'open'),
 (10, 'Parking permit',                        'How do I get a semester parking permit?',                                   FALSE, 'answered'),
 (2, 'Project extension',                      'Requesting three extra days on the OS lab.',                                FALSE, 'answered'),
 (6, 'Reference letter request',               'Could Professor Two write me a reference?',                                 FALSE, 'open'),
 (4, 'Confidential: grade dispute',            'The ML grade seems inconsistent with the rubric; please review privately.', TRUE,  'open'),
 (5, 'Wi-Fi credentials',                      'Eduroam keeps disconnecting in the lab.',                                   FALSE, 'answered'),
 (7, 'Internship approval',                    'Does my summer internship count for credit?',                               FALSE, 'open'),
 (9, 'Confidential: visa documentation',       'Need an enrollment letter for my visa renewal; please keep it on file.',    TRUE,  'open');

-- inquiry_replies: staff responses (and a couple of student follow-ups) so threads
-- have real back-and-forth. sender_id -> users. Replies on confidential inquiries
-- (1 and 6) are extra-sensitive loot once IDOR exposes them.
INSERT INTO inquiry_replies (inquiry_id, sender_id, reply_text) VALUES
 (1, 16, 'Your deferral request is received and will be handled confidentially by the chair.'),
 (2, 11, 'CS201 transfers as 3 credits toward your major. I will confirm with the registrar.'),
 (3, 13, 'Your appeal has been received and forwarded to the grading committee.'),
 (5, 11, 'Noted. The registrar will move CS305 to the later slot; re-check your timetable tomorrow.'),
 (5, 5,  'Thank you, confirmed it is fixed.'),
 (6, 16, 'The misconduct appeal AM-2041 is under review; you will be contacted privately.'),
 (7, 16, 'Your card has been reactivated at the east wing. Try again after one hour.'),
 (10, 12,'Approved. I have added the elective manually; welcome to the class.'),
 (12, 16,'Permits are issued at the facilities desk; bring your student ID.'),
 (13, 12,'Extension granted. New deadline is Friday 5pm.'),
 (16, 17,'IT has reset the eduroam profile for the lab; forget the network and reconnect.'),
 (17, 14,'Yes, with a signed supervisor agreement your internship counts for 6 credits.');
