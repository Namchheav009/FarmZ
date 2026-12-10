ALTER TABLE users
    ADD COLUMN full_name VARCHAR(120),
    ADD COLUMN date_of_birth DATE,
    ADD COLUMN sex VARCHAR(16),
    ADD CONSTRAINT users_full_name_nonblank CHECK (length(btrim(full_name)) > 0),
    ADD CONSTRAINT users_sex_allowed CHECK (sex IN ('FEMALE', 'MALE', 'INTERSEX'));
