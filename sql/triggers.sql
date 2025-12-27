CREATE OR REPLACE FUNCTION audit_shows_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_logs (table_name, operation, record_id, new_data, changed_by)
        VALUES ('shows', 'INSERT', NEW.id, row_to_json(NEW)::jsonb, CURRENT_USER);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_logs (table_name, operation, record_id, old_data, new_data, changed_by)
        VALUES ('shows', 'UPDATE', NEW.id, row_to_json(OLD)::jsonb, row_to_json(NEW)::jsonb, CURRENT_USER);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_logs (table_name, operation, record_id, old_data, changed_by)
        VALUES ('shows', 'DELETE', OLD.id, row_to_json(OLD)::jsonb, CURRENT_USER);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_audit_shows ON shows;
CREATE TRIGGER trg_audit_shows
    AFTER INSERT OR UPDATE OR DELETE ON shows
    FOR EACH ROW
    EXECUTE FUNCTION audit_shows_changes();

CREATE OR REPLACE FUNCTION update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_update_shows_timestamp ON shows;
CREATE TRIGGER trg_update_shows_timestamp
    BEFORE UPDATE ON shows
    FOR EACH ROW
    EXECUTE FUNCTION update_timestamp();

DROP TRIGGER IF EXISTS trg_update_users_timestamp ON users;
CREATE TRIGGER trg_update_users_timestamp
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_timestamp();

CREATE OR REPLACE FUNCTION normalize_show_title()
RETURNS TRIGGER AS $$
BEGIN
    NEW.title = TRIM(NEW.title);
    NEW.title = INITCAP(NEW.title);
    NEW.show_type = TRIM(NEW.show_type);
    IF NEW.country IS NOT NULL THEN
        NEW.country = TRIM(NEW.country);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_normalize_show ON shows;
CREATE TRIGGER trg_normalize_show
    BEFORE INSERT OR UPDATE ON shows
    FOR EACH ROW
    EXECUTE FUNCTION normalize_show_title();

CREATE OR REPLACE FUNCTION audit_genres_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO audit_logs (table_name, operation, record_id, new_data, changed_by)
        VALUES ('genres', 'INSERT', NEW.id, row_to_json(NEW)::jsonb, CURRENT_USER);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO audit_logs (table_name, operation, record_id, old_data, new_data, changed_by)
        VALUES ('genres', 'UPDATE', NEW.id, row_to_json(OLD)::jsonb, row_to_json(NEW)::jsonb, CURRENT_USER);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO audit_logs (table_name, operation, record_id, old_data, changed_by)
        VALUES ('genres', 'DELETE', OLD.id, row_to_json(OLD)::jsonb, CURRENT_USER);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_audit_genres ON genres;
CREATE TRIGGER trg_audit_genres
    AFTER INSERT OR UPDATE OR DELETE ON genres
    FOR EACH ROW
    EXECUTE FUNCTION audit_genres_changes();

CREATE OR REPLACE FUNCTION validate_release_year()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.release_year > EXTRACT(YEAR FROM CURRENT_DATE) + 2 THEN
        RAISE EXCEPTION 'Release year % is too far in the future', NEW.release_year;
    END IF;
    IF NEW.release_year < 1888 THEN
        RAISE EXCEPTION 'Release year % is before cinema was invented', NEW.release_year;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validate_release_year ON shows;
CREATE TRIGGER trg_validate_release_year
    BEFORE INSERT OR UPDATE ON shows
    FOR EACH ROW
    WHEN (NEW.release_year IS NOT NULL)
    EXECUTE FUNCTION validate_release_year();
