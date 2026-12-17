-- ============================================================================
-- 1. SCHEMA & ENUM TYPES
-- ============================================================================
CREATE SCHEMA IF NOT EXISTS sahypa;
SET search_path TO sahypa, public;

DROP TYPE IF EXISTS users_role CASCADE;
DROP TYPE IF EXISTS attendance_status CASCADE;
DROP TYPE IF EXISTS submission_status CASCADE;
DROP TYPE IF EXISTS booking_status CASCADE;
DROP TYPE IF EXISTS event_status CASCADE;
DROP TYPE IF EXISTS registration_status CASCADE;
DROP TYPE IF EXISTS invoice_status CASCADE;

CREATE TYPE users_role AS ENUM ('student', 'parent', 'teacher', 'admin', 'staff');
CREATE TYPE attendance_status AS ENUM ('present', 'a', 'l', 'e');
CREATE TYPE submission_status AS ENUM ('pending', 'submitted', 'graded', 'late');
CREATE TYPE booking_status AS ENUM ('booked', 'completed', 'cancelled');
CREATE TYPE event_status AS ENUM ('upcoming', 'ongoing', 'completed', 'cancelled');
CREATE TYPE registration_status AS ENUM ('registered', 'attended', 'cancelled');
CREATE TYPE invoice_status AS ENUM ('unpaid', 'paid', 'overdue', 'refunded');

-- ============================================================================
-- 2. TABLES (17 CORE TABLES)
-- ============================================================================
DROP TABLE IF EXISTS
    parent_students,
    group_enrollments,
    attendance,
    homework_submissions,
    support_bookings,
    assessment_results,
    event_registrations,
    schedule_lessons,
    homeworks,
    support_lessons,
    assessments,
    groups,
    courses,
    messages,
    invoices,
    events,
    users
CASCADE;

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    pass TEXT NOT NULL,
    phone_number VARCHAR(50),
    role users_role NOT NULL DEFAULT 'student',
    registered_date DATE NOT NULL DEFAULT CURRENT_DATE,
    updated_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE parent_students (
    id SERIAL PRIMARY KEY,
    parent_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    student_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    relationship VARCHAR(50) DEFAULT 'parent',
    UNIQUE (parent_id, student_id),
    CHECK (parent_id <> student_id)
);

CREATE TABLE courses (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    level VARCHAR(20),
    description TEXT,
    price NUMERIC(10, 2) NOT NULL DEFAULT 0.00
);

CREATE TABLE groups (
    id SERIAL PRIMARY KEY,
    course_id INT NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
    teacher_id INT REFERENCES users(id) ON DELETE SET NULL,
    name VARCHAR(100) NOT NULL,
    start_date DATE,
    end_date DATE
);

CREATE TABLE group_enrollments (
    id SERIAL PRIMARY KEY,
    group_id INT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    student_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    enrolled_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    UNIQUE (group_id, student_id)
);

CREATE TABLE schedule_lessons (
    id SERIAL PRIMARY KEY,
    group_id INT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    lesson_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    topic VARCHAR(255),
    room VARCHAR(50)
);

CREATE TABLE attendance (
    id SERIAL PRIMARY KEY,
    schedule_lesson_id INT NOT NULL REFERENCES schedule_lessons(id) ON DELETE CASCADE,
    student_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status attendance_status NOT NULL DEFAULT 'present',
    notes TEXT,
    UNIQUE (schedule_lesson_id, student_id)
);

CREATE TABLE homeworks (
    id SERIAL PRIMARY KEY,
    group_id INT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    due_date TIMESTAMP
);

CREATE TABLE homework_submissions (
    id SERIAL PRIMARY KEY,
    homework_id INT NOT NULL REFERENCES homeworks(id) ON DELETE CASCADE,
    student_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status submission_status NOT NULL DEFAULT 'pending',
    score NUMERIC(5, 2),
    feedback TEXT,
    UNIQUE (homework_id, student_id)
);

CREATE TABLE support_lessons (
    id SERIAL PRIMARY KEY,
    group_id INT REFERENCES groups(id) ON DELETE SET NULL,
    teacher_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    lesson_datetime TIMESTAMP NOT NULL,
    max_students INT NOT NULL DEFAULT 5
);

CREATE TABLE support_bookings (
    id SERIAL PRIMARY KEY,
    support_lesson_id INT NOT NULL REFERENCES support_lessons(id) ON DELETE CASCADE,
    student_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status booking_status NOT NULL DEFAULT 'booked',
    booked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (support_lesson_id, student_id)
);

CREATE TABLE assessments (
    id SERIAL PRIMARY KEY,
    group_id INT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    assessment_date DATE NOT NULL,
    max_score NUMERIC(6, 2) NOT NULL DEFAULT 100.00
);

CREATE TABLE assessment_results (
    id SERIAL PRIMARY KEY,
    assessment_id INT NOT NULL REFERENCES assessments(id) ON DELETE CASCADE,
    student_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    score NUMERIC(6, 2) NOT NULL,
    graded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (assessment_id, student_id)
);

CREATE TABLE events (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    event_date TIMESTAMP NOT NULL,
    location VARCHAR(255),
    status event_status NOT NULL DEFAULT 'upcoming'
);

CREATE TABLE event_registrations (
    id SERIAL PRIMARY KEY,
    event_id INT NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status registration_status NOT NULL DEFAULT 'registered',
    registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (event_id, user_id)
);

CREATE TABLE messages (
    id SERIAL PRIMARY KEY,
    sender_id INT REFERENCES users(id) ON DELETE SET NULL,
    recipient_id INT REFERENCES users(id) ON DELETE CASCADE,
    subject VARCHAR(255),
    body TEXT NOT NULL,
    sent_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_read BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE invoices (
    id SERIAL PRIMARY KEY,
    student_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    course_id INT REFERENCES courses(id) ON DELETE SET NULL,
    amount NUMERIC(10, 2) NOT NULL,
    status invoice_status NOT NULL DEFAULT 'unpaid',
    issued_date DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date DATE
);

-- ============================================================================
-- 3. BULK INSERTS (10 ROWS PER TABLE WITH EXPLICIT IDs)
-- ============================================================================
INSERT INTO users (id, name, email, pass, phone_number, role)
VALUES
    (1,  'Myrat Annayev',   'myrat.parent@sahypa.biz',  'hash_1',  '+99361000001', 'parent'),
    (2,  'Jeren Berdiyeva', 'jeren.parent@sahypa.biz',  'hash_2',  '+99361000002', 'parent'),
    (3,  'Aylar Annayeva',  'aylar@sahypa.biz',         'hash_3',  '+99361000003', 'student'),
    (4,  'Batyr Annayev',   'batyr@sahypa.biz',         'hash_4',  '+99361000004', 'student'),
    (5,  'Merdan Berdiyev', 'merdan@sahypa.biz',        'hash_5',  '+99361000005', 'student'),
    (6,  'Selbi Orazova',   'selbi@sahypa.biz',         'hash_6',  '+99361000006', 'student'),
    (7,  'Dowlet Atayev',   'dowlet@sahypa.biz',        'hash_7',  '+99361000007', 'student'),
    (8,  'Elena Weber',     'elena.teacher@sahypa.biz', 'hash_8',  '+99361000008', 'teacher'),
    (9,  'Timur Geldiyev',  'timur.teacher@sahypa.biz', 'hash_9',  '+99361000009', 'teacher'),
    (10, 'Admin Sahypa',    'admin@sahypa.biz',         'hash_10', '+99361000010', 'admin');

INSERT INTO parent_students (id, parent_id, student_id, relationship)
VALUES
    (1,  1, 3, 'father'),
    (2,  1, 4, 'father'),
    (3,  2, 5, 'mother'),
    (4,  2, 6, 'guardian'),
    (5,  1, 7, 'uncle'),
    (6,  2, 3, 'aunt'),
    (7,  2, 4, 'aunt'),
    (8,  1, 5, 'uncle'),
    (9,  1, 6, 'guardian'),
    (10, 2, 7, 'mother');

INSERT INTO courses (id, title, level, description, price)
VALUES
    (1,  'German Language',       'A1',    'Beginner German for everyday life',                       450.00),
    (2,  'German Language',       'A2',    'Elementary German communication',                         480.00),
    (3,  'German Language',       'B1',    'Intermediate German grammar and speaking',                550.00),
    (4,  'German Language',       'B1+',   'Upper-intermediate bridge course',                        580.00),
    (5,  'German Language',       'B2',    'Independent speaker exam prep',                           620.00),
    (6,  'German Language',       'C1',    'Advanced academic German',                                700.00),
    (7,  'English Speaking Club', 'A2-B1', 'Conversational practice twice a week',                    300.00),
    (8,  'IELTS Preparation',     'B2+',   'Exam strategy for reading, writing, listening, speaking', 650.00),
    (9,  'TestDaF Preparation',   'B2-C1', 'Intensive prep for German university admission',          750.00),
    (10, 'Kids German',           'A1',    'Interactive German for ages 8-12',                        400.00);

INSERT INTO groups (id, course_id, teacher_id, name, start_date, end_date)
VALUES
    (1,  1,  8, 'DE-A1-Morning-01',   '2026-10-01', '2026-12-20'),
    (2,  2,  8, 'DE-A2-Morning-02',   '2026-10-05', '2026-12-22'),
    (3,  3,  9, 'DE-B1-Evening-01',   '2026-10-01', '2026-12-20'),
    (4,  4,  9, 'DE-B1+-Evening-02',  '2026-10-10', '2026-12-25'),
    (5,  5,  8, 'DE-B2-Afternoon-01', '2026-10-03', '2026-12-24'),
    (6,  6,  9, 'DE-C1-Evening-01',   '2026-10-07', '2026-12-28'),
    (7,  7,  8, 'EN-Speak-Sat-01',    '2026-10-04', '2026-12-21'),
    (8,  8,  9, 'IELTS-Intensive-01', '2026-10-02', '2026-12-19'),
    (9,  9,  8, 'TestDaF-Prep-01',    '2026-10-06', '2026-12-23'),
    (10, 10, 9, 'DE-Kids-01',         '2026-10-08', '2026-12-26');

INSERT INTO group_enrollments (id, group_id, student_id, status)
VALUES
    (1,  1,  3, 'active'),
    (2,  1,  4, 'active'),
    (3,  2,  5, 'active'),
    (4,  3,  6, 'active'),
    (5,  3,  7, 'active'),
    (6,  4,  3, 'active'),
    (7,  5,  4, 'active'),
    (8,  7,  5, 'active'),
    (9,  8,  6, 'active'),
    (10, 10, 7, 'active');

INSERT INTO schedule_lessons (id, group_id, lesson_date, start_time, end_time, topic, room)
VALUES
    (1,  1,  '2026-12-15', '09:00', '10:30', 'Alphabet & Greetings',        'Room 101'),
    (2,  1,  '2026-12-17', '09:00', '10:30', 'Modalverben & Alltag',        'Room 101'),
    (3,  2,  '2026-12-15', '11:00', '12:30', 'Perfekt Tense',               'Room 102'),
    (4,  3,  '2026-12-15', '18:00', '19:30', 'Nebensätze mit weil & dass',  'Room 204'),
    (5,  4,  '2026-12-16', '18:00', '19:30', 'Konjunktiv II',               'Room 205'),
    (6,  5,  '2026-12-16', '15:00', '16:30', 'Passiv Forms',                'Room 103'),
    (7,  6,  '2026-12-17', '18:30', '20:00', 'Academic Essay Structure',    'Room 206'),
    (8,  7,  '2026-12-19', '10:00', '11:30', 'Travel & Culture Discussion', 'Room 104'),
    (9,  8,  '2026-12-18', '17:00', '18:30', 'IELTS Writing Task 2',        'Room 201'),
    (10, 10, '2026-12-18', '14:00', '15:30', 'Colors, Numbers & Animals',   'Room 105');

INSERT INTO attendance (id, schedule_lesson_id, student_id, status, notes)
VALUES
    (1,  1, 3, 'present', NULL),
    (2,  1, 4, 'l',       'Arrived 10 minutes late'),
    (3,  2, 3, 'present', NULL),
    (4,  2, 4, 'a',       'Absent without notice'),
    (5,  3, 5, 'present', NULL),
    (6,  4, 6, 'e',       'Excused - medical appointment'),
    (7,  4, 7, 'present', NULL),
    (8,  5, 3, 'present', NULL),
    (9,  6, 4, 'present', NULL),
    (10, 8, 5, 'l',       'Traffic delay');

INSERT INTO homeworks (id, group_id, title, description, due_date)
VALUES
    (1,  1,  'Workbook p. 12-13',       'Exercises 1 to 4 on greetings',      '2026-12-18 23:59:00'),
    (2,  1,  'Workbook p. 24-25',       'Complete exercises on modal verbs',  '2026-12-20 23:59:00'),
    (3,  2,  'Perfekt Practice Sheet',  'Write 15 sentences in Perfekt',      '2026-12-19 23:59:00'),
    (4,  3,  'Short Essay (120 words)', 'Weekend plans with weil/dass',       '2026-12-21 23:59:00'),
    (5,  4,  'Konjunktiv II Quiz Prep', 'Complete online handout',            '2026-12-22 23:59:00'),
    (6,  5,  'News Article Summary',    'Summarize a short DW article',       '2026-12-22 23:59:00'),
    (7,  6,  'C1 Argument Essay',       'Write 250 words on technology',      '2026-12-24 23:59:00'),
    (8,  7,  'Prepare 2-min Speech',    'Topic: Favorite city',               '2026-12-21 23:59:00'),
    (9,  8,  'IELTS Reading Test 4',    'Timed 60-minute reading mock',       '2026-12-23 23:59:00'),
    (10, 10, 'Vocabulary Flashcards',   'Learn 20 animal names',              '2026-12-20 23:59:00');

INSERT INTO homework_submissions (id, homework_id, student_id, status, score, feedback)
VALUES
    (1,  1,  3, 'graded',    95.00,  'Excellent work'),
    (2,  1,  4, 'graded',    82.00,  'Check verb endings'),
    (3,  2,  3, 'submitted', NULL,   NULL),
    (4,  3,  5, 'graded',    90.00,  'Very clear sentences'),
    (5,  4,  6, 'late',      78.00,  'Submitted after deadline'),
    (6,  4,  7, 'graded',    88.50,  'Good structure'),
    (7,  5,  3, 'pending',   NULL,   NULL),
    (8,  6,  4, 'graded',    91.00,  'Strong vocabulary'),
    (9,  8,  5, 'submitted', NULL,   NULL),
    (10, 10, 7, 'graded',    100.00, 'Perfect!');

INSERT INTO support_lessons (id, group_id, teacher_id, title, lesson_datetime, max_students)
VALUES
    (1,  1,  8, 'A1 Pronunciation Clinic', '2026-12-18 15:00:00', 6),
    (2,  1,  8, 'Modal Verbs Q&A',         '2026-12-19 15:00:00', 6),
    (3,  2,  8, 'Perfekt vs Präteritum',   '2026-12-20 14:00:00', 5),
    (4,  3,  9, 'B1 Writing Feedback',     '2026-12-20 16:00:00', 5),
    (5,  4,  9, 'Konjunktiv II Practice',  '2026-12-21 15:00:00', 6),
    (6,  5,  8, 'B2 Listening Drill',      '2026-12-21 17:00:00', 8),
    (7,  6,  9, 'C1 Speaking Mock',        '2026-12-22 18:00:00', 4),
    (8,  7,  8, 'Fluency Builder Session', '2026-12-22 16:00:00', 8),
    (9,  8,  9, 'IELTS Task 1 Graphs',     '2026-12-23 15:00:00', 6),
    (10, 10, 9, 'Kids Reading Games',      '2026-12-23 13:00:00', 10);

INSERT INTO support_bookings (id, support_lesson_id, student_id, status)
VALUES
    (1,  1,  3, 'booked'),
    (2,  1,  4, 'booked'),
    (3,  2,  3, 'completed'),
    (4,  3,  5, 'booked'),
    (5,  4,  6, 'cancelled'),
    (6,  4,  7, 'booked'),
    (7,  5,  3, 'booked'),
    (8,  6,  4, 'booked'),
    (9,  8,  5, 'booked'),
    (10, 10, 7, 'completed');

INSERT INTO assessments (id, group_id, title, assessment_date, max_score)
VALUES
    (1,  1,  'A1 Module 1 Quiz',       '2026-11-10', 100.00),
    (2,  1,  'A1 Module 2 Quiz',       '2026-12-10', 100.00),
    (3,  2,  'A2 Mid-Term Exam',       '2026-11-25', 100.00),
    (4,  3,  'B1 Grammar Test',        '2026-12-12', 100.00),
    (5,  4,  'B1+ Reading Check',      '2026-12-14', 100.00),
    (6,  5,  'B2 Mock Exam 1',         '2026-12-11', 100.00),
    (7,  6,  'C1 Essay Assessment',    '2026-12-13', 100.00),
    (8,  7,  'Speaking Progress Check','2026-12-12', 50.00),
    (9,  8,  'IELTS Full Mock 1',      '2026-12-14', 9.00),
    (10, 10, 'Kids Vocabulary Quiz',   '2026-12-15', 50.00);

INSERT INTO assessment_results (id, assessment_id, student_id, score)
VALUES
    (1,  1,  3, 89.50),
    (2,  1,  4, 76.00),
    (3,  2,  3, 92.00),
    (4,  2,  4, 81.50),
    (5,  3,  5, 88.00),
    (6,  4,  6, 94.00),
    (7,  4,  7, 85.00),
    (8,  5,  3, 90.00),
    (9,  8,  5, 44.00),
    (10, 10, 7, 48.00);

INSERT INTO events (id, title, description, event_date, location, status)
VALUES
    (1,  'German Speaking Club',     'Conversation evening for all levels',   '2026-12-20 16:00:00', 'Main Hall',       'upcoming'),
    (2,  'Open Day Ashgabat',        'Free trial lessons and consultation',   '2026-12-22 10:00:00', 'Branch Ashgabat', 'upcoming'),
    (3,  'Open Day Anew',            'Meet teachers and take placement test', '2026-12-23 11:00:00', 'Branch Anew',     'upcoming'),
    (4,  'Study in Germany Seminar', 'University admission guide',            '2026-12-25 17:00:00', 'Room 201',        'upcoming'),
    (5,  'Movie Night (German)',     'Screening with German subtitles',       '2026-12-26 18:00:00', 'Main Hall',       'upcoming'),
    (6,  'Winter Exam Workshop',     'Tips for Goethe & TestDaF',             '2026-12-27 14:00:00', 'Room 103',        'upcoming'),
    (7,  'Kids Craft Day',           'German holiday vocabulary workshop',    '2026-12-28 13:00:00', 'Room 105',        'upcoming'),
    (8,  'Autumn Speaking Club',     'Past conversation meetup',              '2026-11-15 16:00:00', 'Main Hall',       'completed'),
    (9,  'IELTS Strategy Webinar',   'Online Q&A with instructor',            '2026-11-28 19:00:00', 'Online (Zoom)',   'completed'),
    (10, 'Grammar Marathon',         'Cancelled due to schedule shift',       '2026-12-05 15:00:00', 'Room 101',        'cancelled');

INSERT INTO event_registrations (id, event_id, user_id, status)
VALUES
    (1,  1, 3, 'registered'),
    (2,  1, 4, 'registered'),
    (3,  1, 5, 'registered'),
    (4,  2, 1, 'registered'),
    (5,  2, 2, 'registered'),
    (6,  4, 6, 'registered'),
    (7,  4, 7, 'registered'),
    (8,  8, 3, 'attended'),
    (9,  8, 4, 'attended'),
    (10, 9, 6, 'cancelled');

INSERT INTO messages (id, sender_id, recipient_id, subject, body, is_read)
VALUES
    (1,  8,  1,  'Progress Update: Aylar',     'Aylar scored 92 on Module 2 Quiz.',                FALSE),
    (2,  8,  1,  'Attendance Note: Batyr',     'Batyr was absent on Dec 17.',                      FALSE),
    (3,  9,  2,  'Merdan Homework',            'Great job on the Perfekt practice sheet.',         TRUE),
    (4,  10, 3,  'Welcome to Sahypa',          'Your student portal is active.',                   TRUE),
    (5,  10, 4,  'Invoice Reminder',           'Please check your upcoming tuition due date.',     FALSE),
    (6,  10, 5,  'Speaking Club Invite',       'Join us this Saturday in Main Hall.',              TRUE),
    (7,  9,  6,  'Excused Absence Confirmed',  'Thanks for letting us know about the appointment.',TRUE),
    (8,  8,  7,  'Kids Quiz Result',           'Dowlet scored 48/50!',                             FALSE),
    (9,  1,  8,  'Question about schedule',    'Will there be a lesson on Dec 25?',                TRUE),
    (10, 2,  10, 'Branch transfer',            'Can Merdan attend the Anew branch next month?',    FALSE);

INSERT INTO invoices (id, student_id, course_id, amount, status, issued_date, due_date)
VALUES
    (1,  3, 1,  450.00, 'paid',     '2026-10-01', '2026-10-10'),
    (2,  4, 1,  450.00, 'paid',     '2026-10-01', '2026-10-10'),
    (3,  5, 2,  480.00, 'unpaid',   '2026-12-01', '2026-12-20'),
    (4,  6, 3,  550.00, 'paid',     '2026-10-01', '2026-10-10'),
    (5,  7, 3,  550.00, 'overdue',  '2026-11-01', '2026-11-15'),
    (6,  3, 4,  580.00, 'unpaid',   '2026-12-05', '2026-12-25'),
    (7,  4, 5,  620.00, 'paid',     '2026-10-03', '2026-10-12'),
    (8,  5, 7,  300.00, 'paid',     '2026-10-04', '2026-10-14'),
    (9,  6, 8,  650.00, 'unpaid',   '2026-12-02', '2026-12-22'),
    (10, 7, 10, 400.00, 'refunded', '2026-10-08', '2026-10-18');

-- ============================================================================
-- 4. SEQUENCE SYNCHRONIZATION
-- ============================================================================
SELECT setval(pg_get_serial_sequence('sahypa.users',                'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.users));
SELECT setval(pg_get_serial_sequence('sahypa.parent_students',      'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.parent_students));
SELECT setval(pg_get_serial_sequence('sahypa.courses',              'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.courses));
SELECT setval(pg_get_serial_sequence('sahypa.groups',               'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.groups));
SELECT setval(pg_get_serial_sequence('sahypa.group_enrollments',    'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.group_enrollments));
SELECT setval(pg_get_serial_sequence('sahypa.schedule_lessons',     'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.schedule_lessons));
SELECT setval(pg_get_serial_sequence('sahypa.attendance',           'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.attendance));
SELECT setval(pg_get_serial_sequence('sahypa.homeworks',            'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.homeworks));
SELECT setval(pg_get_serial_sequence('sahypa.homework_submissions', 'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.homework_submissions));
SELECT setval(pg_get_serial_sequence('sahypa.support_lessons',      'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.support_lessons));
SELECT setval(pg_get_serial_sequence('sahypa.support_bookings',     'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.support_bookings));
SELECT setval(pg_get_serial_sequence('sahypa.assessments',          'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.assessments));
SELECT setval(pg_get_serial_sequence('sahypa.assessment_results',   'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.assessment_results));
SELECT setval(pg_get_serial_sequence('sahypa.events',               'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.events));
SELECT setval(pg_get_serial_sequence('sahypa.event_registrations',  'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.event_registrations));
SELECT setval(pg_get_serial_sequence('sahypa.messages',             'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.messages));
SELECT setval(pg_get_serial_sequence('sahypa.invoices',             'id'), (SELECT COALESCE(MAX(id), 1) FROM sahypa.invoices));

-- ============================================================================
-- 5. FUNCTIONS & TRIGGERS
-- ============================================================================
CREATE OR REPLACE FUNCTION set_updated_date()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_date := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_set_updated_date
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION set_updated_date();

CREATE OR REPLACE FUNCTION check_parent_student_roles()
RETURNS TRIGGER AS $$
DECLARE
    v_parent_role users_role;
    v_student_role users_role;
BEGIN
    SELECT role INTO v_parent_role FROM users WHERE id = NEW.parent_id;
    SELECT role INTO v_student_role FROM users WHERE id = NEW.student_id;

    IF v_parent_role IS DISTINCT FROM 'parent' THEN
        RAISE EXCEPTION 'User % does not have role ''parent''', NEW.parent_id;
    END IF;

    IF v_student_role IS DISTINCT FROM 'student' THEN
        RAISE EXCEPTION 'User % does not have role ''student''', NEW.student_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_parent_students_check_roles
BEFORE INSERT OR UPDATE OF parent_id, student_id ON parent_students
FOR EACH ROW
EXECUTE FUNCTION check_parent_student_roles();

CREATE OR REPLACE FUNCTION check_support_lesson_capacity()
RETURNS TRIGGER AS $$
DECLARE
    v_max_students INT;
    v_current_booked INT;
BEGIN
    IF NEW.status = 'booked' THEN
        SELECT max_students INTO v_max_students
        FROM support_lessons
        WHERE id = NEW.support_lesson_id;

        SELECT COUNT(*) INTO v_current_booked
        FROM support_bookings
        WHERE support_lesson_id = NEW.support_lesson_id
          AND status = 'booked'
          AND (TG_OP = 'INSERT' OR id <> NEW.id);

        IF v_current_booked >= v_max_students THEN
            RAISE EXCEPTION 'Support lesson % has reached max capacity (%)',
                NEW.support_lesson_id, v_max_students;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_support_bookings_check_capacity
BEFORE INSERT OR UPDATE OF support_lesson_id, status ON support_bookings
FOR EACH ROW
EXECUTE FUNCTION check_support_lesson_capacity();

CREATE OR REPLACE FUNCTION notify_parent_on_attendance_issue()
RETURNS TRIGGER AS $$
DECLARE
    v_student_name VARCHAR(255);
    v_lesson_date DATE;
    v_teacher_id INT;
    v_parent_id INT;
    v_status_label TEXT;
BEGIN
    IF NEW.status IN ('a', 'l') AND (TG_OP = 'INSERT' OR OLD.status IS DISTINCT FROM NEW.status) THEN
        SELECT name INTO v_student_name FROM users WHERE id = NEW.student_id;

        SELECT sl.lesson_date, g.teacher_id
        INTO v_lesson_date, v_teacher_id
        FROM schedule_lessons sl
        JOIN groups g ON g.id = sl.group_id
        WHERE sl.id = NEW.schedule_lesson_id;

        v_status_label := CASE WHEN NEW.status = 'a' THEN 'absent' ELSE 'late' END;

        FOR v_parent_id IN
            SELECT parent_id FROM parent_students WHERE student_id = NEW.student_id
        LOOP
            INSERT INTO messages (sender_id, recipient_id, subject, body, is_read)
            VALUES (
                v_teacher_id,
                v_parent_id,
                format('Attendance Alert: %s', v_student_name),
                format('%s was marked %s on %s.', v_student_name, v_status_label, v_lesson_date),
                FALSE
            );
        END LOOP;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_attendance_notify_parent
AFTER INSERT OR UPDATE OF status ON attendance
FOR EACH ROW
EXECUTE FUNCTION notify_parent_on_attendance_issue();
