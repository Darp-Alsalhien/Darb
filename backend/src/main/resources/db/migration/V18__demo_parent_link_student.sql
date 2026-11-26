-- Link local demo parent@darb.app → student@darb.app when both exist (no-op otherwise).
INSERT INTO parent_student (
    id,
    parent_user_id,
    student_id,
    mosque_id,
    relationship,
    is_primary,
    receives_notifications,
    created_at,
    updated_at,
    version
)
SELECT
    gen_random_uuid(),
    p.id,
    s.id,
    s.mosque_id,
    'FATHER',
    true,
    true,
    NOW(),
    NOW(),
    0
FROM users p
JOIN users su ON su.email = 'student@darb.app'
JOIN students s ON s.user_id = su.id
WHERE p.email = 'parent@darb.app'
  AND p.role = 'PARENT'
  AND NOT EXISTS (
      SELECT 1
      FROM parent_student ps
      WHERE ps.parent_user_id = p.id
        AND ps.student_id = s.id
  );
