ALTER TABLE lesson_assignment
  ADD COLUMN surah_from INTEGER NULL,
  ADD COLUMN ayah_from INTEGER NULL,
  ADD COLUMN surah_to INTEGER NULL,
  ADD COLUMN ayah_to INTEGER NULL;

-- half_page_ids stays NOT NULL; use empty jsonb array '[]' for ayah mode
