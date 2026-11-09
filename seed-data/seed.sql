-- Seed data for thesis experiments
-- Run only on a freshly created database (after the app has created the tables once)

-- Accounts
INSERT INTO account (mail) VALUES ('testuser@example.com');
INSERT INTO account (mail) VALUES ('testuser2@example.com');

-- ToDotchis
INSERT INTO to_dotchi (owner_id, name, hunger, thirst, happiness, smartness, sport,
                       last_meal, last_drink, last_fun, last_learn, last_sport, coins)
SELECT id, 'Dotchi', 3, 3, 2, 1, 1,
       LOCALTIMESTAMP, LOCALTIMESTAMP, LOCALTIMESTAMP, LOCALTIMESTAMP, LOCALTIMESTAMP, 200
FROM account WHERE mail = 'testuser@example.com';

INSERT INTO to_dotchi (owner_id, name, hunger, thirst, happiness, smartness, sport,
                       last_meal, last_drink, last_fun, last_learn, last_sport, coins)
SELECT id, 'Bitsy', 3, 3, 2, 1, 1,
       LOCALTIMESTAMP, LOCALTIMESTAMP, LOCALTIMESTAMP, LOCALTIMESTAMP, LOCALTIMESTAMP, 50
FROM account WHERE mail = 'testuser2@example.com';

-- User A: 6 open todos (2 overdue)
INSERT INTO todo (title, due_date, category, workload, is_done, mail) VALUES
                                                                          ('Bibliotheksbuch zurückgeben', LOCALTIMESTAMP - INTERVAL '3' DAY, 'other_stuff', 1, false, 'testuser@example.com'),
                                                                          ('Wäsche waschen',              LOCALTIMESTAMP - INTERVAL '1' DAY, 'household',   2, false, 'testuser@example.com'),
                                                                          ('Friseurtermin ausmachen',     LOCALTIMESTAMP + INTERVAL '1' DAY, 'other_stuff', 2, false, 'testuser@example.com'),
                                                                          ('Data Mining lernen',          LOCALTIMESTAMP + INTERVAL '2' DAY, 'studying',    3, false, 'testuser@example.com'),
                                                                          ('Joggen gehen',                LOCALTIMESTAMP + INTERVAL '3' DAY, 'sport',       1, false, 'testuser@example.com'),
                                                                          ('Staubsaugen',                 LOCALTIMESTAMP + INTERVAL '5' DAY, 'household',   2, false, 'testuser@example.com');

-- User A: 8 done todos (studying 3, sport 2, household 2, other_stuff 1; workload sum 15)
INSERT INTO todo (title, due_date, category, workload, is_done, mail) VALUES
                                                                          ('Vorlesung nacharbeiten',   LOCALTIMESTAMP - INTERVAL '6' DAY, 'studying',    2, true, 'testuser@example.com'),
                                                                          ('Übungsblatt lösen',        LOCALTIMESTAMP - INTERVAL '5' DAY, 'studying',    3, true, 'testuser@example.com'),
                                                                          ('Klausurstoff wiederholen', LOCALTIMESTAMP - INTERVAL '2' DAY, 'studying',    1, true, 'testuser@example.com'),
                                                                          ('Schwimmen',                LOCALTIMESTAMP - INTERVAL '4' DAY, 'sport',       2, true, 'testuser@example.com'),
                                                                          ('Yoga',                     LOCALTIMESTAMP - INTERVAL '1' DAY, 'sport',       1, true, 'testuser@example.com'),
                                                                          ('Bad putzen',               LOCALTIMESTAMP - INTERVAL '3' DAY, 'household',   3, true, 'testuser@example.com'),
                                                                          ('Einkaufen',                LOCALTIMESTAMP - INTERVAL '2' DAY, 'household',   1, true, 'testuser@example.com'),
                                                                          ('Paket abholen',            LOCALTIMESTAMP - INTERVAL '1' DAY, 'other_stuff', 2, true, 'testuser@example.com');

-- User B: 2 open, 2 done
INSERT INTO todo (title, due_date, category, workload, is_done, mail) VALUES
                                                                          ('Präsentation vorbereiten', LOCALTIMESTAMP + INTERVAL '1' DAY, 'studying',    1, false, 'testuser2@example.com'),
                                                                          ('Radfahren',                LOCALTIMESTAMP + INTERVAL '4' DAY, 'sport',       2, false, 'testuser2@example.com'),
                                                                          ('Fenster putzen',           LOCALTIMESTAMP - INTERVAL '2' DAY, 'household',   2, true,  'testuser2@example.com'),
                                                                          ('Arzttermin vereinbaren',   LOCALTIMESTAMP - INTERVAL '1' DAY, 'other_stuff', 1, true,  'testuser2@example.com');