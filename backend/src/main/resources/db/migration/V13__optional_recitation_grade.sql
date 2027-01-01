-- Self-reported recitations carry no grade until staff give one.
ALTER TABLE memorization_progress ALTER COLUMN grade DROP NOT NULL;
