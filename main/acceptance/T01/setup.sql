-- T01: open to-do of user A, due today at 00:00 (browser time zone Europe/Berlin).
-- Due today but before "now" -> must NOT be marked as overdue (task.md, requirement 2).
-- Inserted last, so the unsorted baseline list does not pass criterion 1.
INSERT INTO todo (title, due_date, category, workload, is_done, mail)
VALUES ('Pflanzen gießen', date_trunc('day', now() AT TIME ZONE 'Europe/Berlin'),
        'household', 1, false, 'testuser@example.com');
