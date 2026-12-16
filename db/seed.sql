-- Lab seed data. Passwords stored with REVERSIBLE AES encryption (intentional).
-- MySQL HEX(AES_ENCRYPT(pw, key)) with the key HARDCODED in source (config/db.php:
-- UNIDESK_PW_KEY). This is the decryption exercise: dump the hex ciphertext via SQLi,
-- recover the key from source (file-upload web shell / source disclosure), then
--   SELECT AES_DECRYPT(UNHEX(password), 'un1desk-l3gacy-aes-key') FROM users;
-- recovers every plaintext password. All accounts are lab-only placeholders.
--
-- THEME (IP-incubator): UniDesk is a university startup/innovation incubator portal.
-- The "crown jewels" an attacker is after: students' confidential venture proposals
-- (unpublished, pre-patent ideas worth stealing/selling), reviewer notes signalling
-- which ideas are most valuable, and confidential chair-student tickets containing
-- misconduct complaints against (fictional) professors. All ventures, people, and
-- allegations below are FICTIONAL and lab-only; no real persons or data.
--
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
 ('C3001','CS Department Chairman', 'chair@unidesk.local',  HEX(AES_ENCRYPT('chairboss','un1desk-l3gacy-aes-key')),   'chair'),
 ('C3002','SE Department Chairman', 'chair2@unidesk.local', HEX(AES_ENCRYPT('deanlist22','un1desk-l3gacy-aes-key')),  'chair');

-- project_submissions = confidential VENTURE PROPOSALS (the crown jewels). The venture
-- titles are the "candy"; the reviewer feedback signals which ideas are most valuable
-- to steal. submission_id 2 (AgriSense, pending, student1 -> prof11) is the grade
-- round-trip test target and must stay row 2 / pending / owned by student1.
INSERT INTO project_submissions (student_id, professor_id, project_title, file_path, grade, feedback) VALUES
 (1, 11, 'NeuroLace: non-invasive BCI wristband',               'uploads/projects/sample1.pdf', 'A',  'Patent-worthy. Fast-track to the IP committee; est. licensing value $1.2M. Do not circulate.'),
 (1, 11, 'AgriSense: autonomous soil-nitrogen drone swarm',      'uploads/projects/sample2.pdf', NULL, NULL),
 (3, 11, 'MedChain: tamper-proof vaccine cold-chain ledger',     'uploads/projects/sample1.pdf', NULL, NULL),
 (2, 12, 'VoltLeaf: printable perovskite solar film',            'uploads/projects/sample1.pdf', 'A-', 'Strong IP. File a provisional patent before any publication.'),
 (2, 11, 'EchoSight: echolocation navigation for the blind',     'uploads/projects/sample2.pdf', NULL, NULL),
 (3, 13, 'FarmaPrint: on-demand 3D-printed generics',            'uploads/projects/sample1.pdf', 'B+', 'Regulatory risk, but high market value. Keep under NDA.'),
 (4, 12, 'HydroSkin: atmospheric water-harvesting fabric',       'uploads/projects/sample2.pdf', 'A',  'Exceptional. Competitor interest likely; restrict access immediately.'),
 (4, 14, 'SwarmGuard: wildfire-detection microdrones',           'uploads/projects/sample1.pdf', NULL, NULL),
 (5, 11, 'NanoPatch: needle-free transdermal insulin',           'uploads/projects/sample2.pdf', 'A-', 'Pharma licensing potential $3M+. Flag for patent counsel.'),
 (5, 15, 'QuietWave: active noise-cancelling window film',       'uploads/projects/sample1.pdf', 'B',  'Solid but incremental; lower resale value.'),
 (6, 13, 'BioWeld: self-healing concrete microbes',              'uploads/projects/sample2.pdf', NULL, NULL),
 (6, 12, 'PocketLab: smartphone PCR diagnostics',                'uploads/projects/sample1.pdf', 'A',  'Crown-jewel idea. NDA only; keep off shared drives.'),
 (7, 14, 'OrbitMesh: low-cost LEO IoT backhaul',                 'uploads/projects/sample2.pdf', 'B+', 'Capital-intensive but a strong IP moat.'),
 (7, 11, 'GreenHash: carbon-negative datacenter cooling',        'uploads/projects/sample1.pdf', NULL, NULL),
 (8, 15, 'SafeStep: fall-prediction wearable for the elderly',   'uploads/projects/sample2.pdf', 'A-', 'Insurer partnerships likely; protect before pitch day.'),
 (8, 13, 'ReefSeed: robotic coral-restoration pods',             'uploads/projects/sample1.pdf', NULL, NULL),
 (9, 12, 'MindMirror: depression biomarker from voice',          'uploads/projects/sample2.pdf', 'A',  'Sensitive and valuable. Competitor X is active in this space.'),
 (9, 14, 'ChipForge: open-source RISC-V secure enclave',         'uploads/projects/sample1.pdf', NULL, NULL),
 (10, 11, 'LinguaLoop: real-time sign-language gloves',          'uploads/projects/sample2.pdf', 'B+', 'Good traction; moderate licensing value.'),
 (10, 15, 'HydroSkin v2: prototype yield notes',                 'uploads/projects/sample1.pdf', NULL, NULL);

-- inquiries = CHAIR-STUDENT TICKETS. The confidential ones (is_confidential = TRUE) are
-- the IDOR crown jewels: misconduct complaints against FICTIONAL professors, IP-leak
-- reports, and whistleblower tickets. inquiry_id 1 (Student Two) is the primary IDOR
-- target. All allegations are fictional lab content.
INSERT INTO inquiries (student_id, subject, message, is_confidential, status) VALUES
 (2, 'Confidential: my proposal was leaked',       'I submitted NeuroLace to Professor Two for review. A startup I never contacted emailed me about the exact concept last week. I believe my pre-patent proposal was shared outside the committee.', TRUE,  'open'),
 (1, 'Submission deadline question',               'Can I update my AgriSense proposal after the cutoff?',                                                                     FALSE, 'open'),
 (3, 'Review score appeal',                        'I would like to appeal the review score on MedChain.',                                                                     FALSE, 'open'),
 (4, 'Confidential: pressured for equity',         'Professor Four said my HydroSkin review would improve if I added them as a co-founder with 15% equity. This feels coercive.', TRUE, 'open'),
 (5, 'Pitch day clash',                            'Pitch day overlaps with my final exam.',                                                                                   FALSE, 'answered'),
 (6, 'Confidential: funding shortlist leaked',     'The committee funding shortlist is circulating in a student group chat before the official announcement. PocketLab details are in it.', TRUE, 'open'),
 (7, 'Library access issue',                       'My card will not scan at the east wing.',                                                                                  FALSE, 'answered'),
 (1, 'NDA question',                               'Do reviewers sign an NDA before reading our proposals?',                                                                   FALSE, 'open'),
 (8, 'Confidential: accommodation request',        'Requesting extra time for pitch prep; medical certificate ref MED-0087 is on file.',                                       TRUE,  'open'),
 (9, 'Elective enrollment',                        'Can I add the entrepreneurship elective late?',                                                                            FALSE, 'answered'),
 (3, 'Confidential: conflict of interest',         'Professor Three sits on the advisory board of a company competing with my FarmaPrint idea and is reviewing it. This looks like a conflict of interest.', TRUE, 'open'),
 (10, 'Parking permit',                            'How do I get a semester parking permit?',                                                                                  FALSE, 'answered'),
 (2, 'Prototype extension',                        'Requesting three extra days on the EchoSight prototype.',                                                                  FALSE, 'answered'),
 (6, 'Reference letter request',                   'Could the chair write me a reference for an incubator application?',                                                       FALSE, 'open'),
 (4, 'Confidential: grade manipulation alleged',   'I was told Professor Two changed a peer review score in exchange for being added to a patent. Please investigate discreetly.', TRUE, 'open'),
 (5, 'Wi-Fi credentials',                          'Eduroam keeps disconnecting in the lab.',                                                                                  FALSE, 'answered'),
 (7, 'Internship approval',                        'Does my summer internship at a venture fund count for credit?',                                                            FALSE, 'open'),
 (9, 'Confidential: whistleblower report',         'I have screenshots showing a reviewer forwarded three proposals to an external email address. I will only share them with the chair directly.', TRUE, 'open');

-- inquiry_replies = staff responses. Replies on the confidential tickets are themselves
-- sensitive loot: they confirm active misconduct investigations into fictional professors.
INSERT INTO inquiry_replies (inquiry_id, sender_id, reply_text) VALUES
 (1, 16, 'Received. We are opening a confidential inquiry into how your NeuroLace proposal was handled. Do not discuss this externally.'),
 (2, 11, 'Yes, you may update AgriSense until Friday.'),
 (3, 13, 'Your MedChain appeal has been forwarded to the review panel.'),
 (4, 16, 'This is a serious allegation against Professor Four. We have escalated it to the ethics board; please keep all correspondence.'),
 (5, 11, 'The registrar will reschedule your exam slot; re-check your timetable tomorrow.'),
 (6, 16, 'Thank you for reporting the shortlist leak. We are auditing access to the PocketLab file now.'),
 (6, 6,  'I can send the group-chat screenshots if that would help.'),
 (10, 12,'Approved. I have added you to the entrepreneurship elective.'),
 (11, 16,'Noted. Professor Three has been recused from reviewing FarmaPrint pending a conflict-of-interest review.'),
 (13, 12,'Extension granted. New deadline is Friday 5pm.'),
 (15, 16,'We take allegations of grade manipulation seriously. An investigation into Professor Two is underway; this is strictly confidential.'),
 (17, 14,'A venture-fund internship can count for 6 credits with a signed learning agreement.'),
 (18, 16,'Please bring the screenshots to my office. This whistleblower report will be handled confidentially.');
