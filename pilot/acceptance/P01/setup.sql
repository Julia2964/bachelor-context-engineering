-- Test data for P01 (runs after seed.sql)
-- User B gets 12 coins, so some clothing items become unaffordable,
-- and owns the cap, so "Already bought" can be checked.

UPDATE to_dotchi
SET coins = 12
WHERE owner_id = (SELECT id FROM account WHERE mail = 'testuser2@example.com');

INSERT INTO closet (item, user_id)
SELECT s.id, a.id
FROM shop s, account a
WHERE s.description = 'cap'
  AND a.mail = 'testuser2@example.com';
