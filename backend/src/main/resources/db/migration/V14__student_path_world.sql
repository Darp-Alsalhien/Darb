ALTER TABLE students ADD COLUMN path_world varchar(20) NOT NULL DEFAULT 'VALLEY';
ALTER TABLE students ADD CONSTRAINT chk_students_path_world
    CHECK (path_world IN ('VALLEY', 'STARS', 'GARDEN', 'SEA', 'SUMMIT'));
