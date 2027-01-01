ALTER TABLE memorization_progress ADD COLUMN self_reported boolean NOT NULL DEFAULT false;
ALTER TABLE memorization_progress ADD COLUMN verified_at timestamp with time zone;
ALTER TABLE memorization_progress ADD COLUMN verified_by uuid REFERENCES users (id);

ALTER TABLE attendance ADD COLUMN excuse_self_submitted boolean NOT NULL DEFAULT false;

CREATE TABLE encouragements (
    id uuid PRIMARY KEY,
    parent_user_id uuid NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    student_id uuid NOT NULL REFERENCES students (id) ON DELETE CASCADE,
    code varchar(20) NOT NULL,
    version bigint NOT NULL DEFAULT 0,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone,
    CONSTRAINT chk_encouragements_code CHECK (code IN ('MASHALLAH', 'PROUD', 'KEEP_GOING', 'WELL_DONE', 'DUA'))
);

CREATE INDEX encouragements_student_created_idx ON encouragements (student_id, created_at);
