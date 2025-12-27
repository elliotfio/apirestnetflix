DROP TABLE IF EXISTS audit_logs CASCADE;
DROP TABLE IF EXISTS show_genres CASCADE;
DROP TABLE IF EXISTS shows CASCADE;
DROP TABLE IF EXISTS genres CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    hashed_password VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    is_admin BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_email_format CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT chk_username_length CHECK (LENGTH(username) >= 3)
);

CREATE TABLE genres (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_genre_name_length CHECK (LENGTH(name) >= 2)
);

CREATE TABLE shows (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    show_type VARCHAR(20) NOT NULL,
    director VARCHAR(255),
    cast_members TEXT,
    country VARCHAR(100),
    date_added DATE,
    release_year INTEGER,
    rating VARCHAR(20),
    duration VARCHAR(50),
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_show_type CHECK (show_type IN ('Movie', 'TV Show')),
    CONSTRAINT chk_release_year CHECK (release_year >= 1900 AND release_year <= EXTRACT(YEAR FROM CURRENT_DATE) + 5),
    CONSTRAINT chk_title_not_empty CHECK (LENGTH(TRIM(title)) > 0)
);

CREATE TABLE show_genres (
    id SERIAL PRIMARY KEY,
    show_id INTEGER NOT NULL,
    genre_id INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_show FOREIGN KEY (show_id) REFERENCES shows(id) ON DELETE CASCADE,
    CONSTRAINT fk_genre FOREIGN KEY (genre_id) REFERENCES genres(id) ON DELETE CASCADE,
    CONSTRAINT unique_show_genre UNIQUE (show_id, genre_id)
);

CREATE TABLE audit_logs (
    id SERIAL PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    operation VARCHAR(10) NOT NULL,
    record_id INTEGER,
    old_data JSONB,
    new_data JSONB,
    changed_by VARCHAR(100),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_operation CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE'))
);

CREATE INDEX idx_shows_title ON shows(title);
CREATE INDEX idx_shows_type ON shows(show_type);
CREATE INDEX idx_shows_release_year ON shows(release_year);
CREATE INDEX idx_shows_country ON shows(country);
CREATE INDEX idx_genres_name ON genres(name);
CREATE INDEX idx_show_genres_show ON show_genres(show_id);
CREATE INDEX idx_show_genres_genre ON show_genres(genre_id);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_audit_logs_table ON audit_logs(table_name);
CREATE INDEX idx_audit_logs_operation ON audit_logs(operation);

CREATE OR REPLACE FUNCTION get_show_by_id(p_id INTEGER)
RETURNS TABLE (
    id INTEGER,
    title VARCHAR(255),
    show_type VARCHAR(20),
    director VARCHAR(255),
    cast_members TEXT,
    country VARCHAR(100),
    date_added DATE,
    release_year INTEGER,
    rating VARCHAR(20),
    duration VARCHAR(50),
    description TEXT,
    genres TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        s.id, s.title, s.show_type, s.director, s.cast_members,
        s.country, s.date_added, s.release_year, s.rating, 
        s.duration, s.description,
        STRING_AGG(g.name, ', ' ORDER BY g.name) AS genres
    FROM shows s
    LEFT JOIN show_genres sg ON s.id = sg.show_id
    LEFT JOIN genres g ON sg.genre_id = g.id
    WHERE s.id = p_id
    GROUP BY s.id, s.title, s.show_type, s.director, s.cast_members, 
             s.country, s.date_added, s.release_year, s.rating, 
             s.duration, s.description;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION search_shows(p_query TEXT, p_limit INTEGER DEFAULT 50)
RETURNS TABLE (
    id INTEGER,
    title VARCHAR(255),
    show_type VARCHAR(20),
    director VARCHAR(255),
    release_year INTEGER,
    rating VARCHAR(20),
    description TEXT,
    relevance REAL
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        s.id, s.title, s.show_type, s.director, s.release_year, s.rating, s.description,
        (CASE 
            WHEN LOWER(s.title) = LOWER(p_query) THEN 1.0
            WHEN LOWER(s.title) LIKE LOWER(p_query) || '%' THEN 0.8
            WHEN LOWER(s.title) LIKE '%' || LOWER(p_query) || '%' THEN 0.6
            WHEN LOWER(s.description) LIKE '%' || LOWER(p_query) || '%' THEN 0.4
            ELSE 0.2
        END)::REAL AS relevance
    FROM shows s
    WHERE LOWER(s.title) LIKE '%' || LOWER(p_query) || '%'
        OR LOWER(s.description) LIKE '%' || LOWER(p_query) || '%'
        OR LOWER(s.director) LIKE '%' || LOWER(p_query) || '%'
        OR LOWER(s.cast_members) LIKE '%' || LOWER(p_query) || '%'
    ORDER BY relevance DESC, s.title ASC
    LIMIT p_limit;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION add_show(
    p_title VARCHAR(255),
    p_show_type VARCHAR(20),
    p_director VARCHAR(255) DEFAULT NULL,
    p_cast_members TEXT DEFAULT NULL,
    p_country VARCHAR(100) DEFAULT NULL,
    p_date_added DATE DEFAULT CURRENT_DATE,
    p_release_year INTEGER DEFAULT NULL,
    p_rating VARCHAR(20) DEFAULT NULL,
    p_duration VARCHAR(50) DEFAULT NULL,
    p_description TEXT DEFAULT NULL
)
RETURNS INTEGER AS $$
DECLARE
    v_new_id INTEGER;
BEGIN
    INSERT INTO shows (title, show_type, director, cast_members, country,
        date_added, release_year, rating, duration, description)
    VALUES (p_title, p_show_type, p_director, p_cast_members, p_country,
        p_date_added, p_release_year, p_rating, p_duration, p_description)
    RETURNING id INTO v_new_id;
    RETURN v_new_id;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION update_show(
    p_id INTEGER,
    p_title VARCHAR(255) DEFAULT NULL,
    p_show_type VARCHAR(20) DEFAULT NULL,
    p_director VARCHAR(255) DEFAULT NULL,
    p_cast_members TEXT DEFAULT NULL,
    p_country VARCHAR(100) DEFAULT NULL,
    p_release_year INTEGER DEFAULT NULL,
    p_rating VARCHAR(20) DEFAULT NULL,
    p_duration VARCHAR(50) DEFAULT NULL,
    p_description TEXT DEFAULT NULL
)
RETURNS BOOLEAN AS $$
DECLARE
    v_exists BOOLEAN;
BEGIN
    SELECT EXISTS(SELECT 1 FROM shows WHERE id = p_id) INTO v_exists;
    IF NOT v_exists THEN RETURN FALSE; END IF;
    
    UPDATE shows SET
        title = COALESCE(p_title, title),
        show_type = COALESCE(p_show_type, show_type),
        director = COALESCE(p_director, director),
        cast_members = COALESCE(p_cast_members, cast_members),
        country = COALESCE(p_country, country),
        release_year = COALESCE(p_release_year, release_year),
        rating = COALESCE(p_rating, rating),
        duration = COALESCE(p_duration, duration),
        description = COALESCE(p_description, description),
        updated_at = CURRENT_TIMESTAMP
    WHERE id = p_id;
    RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION delete_show(p_id INTEGER)
RETURNS BOOLEAN AS $$
DECLARE
    v_deleted INTEGER;
BEGIN
    DELETE FROM shows WHERE id = p_id;
    GET DIAGNOSTICS v_deleted = ROW_COUNT;
    RETURN v_deleted > 0;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_shows_by_genre(p_genre_name VARCHAR(100))
RETURNS TABLE (
    id INTEGER,
    title VARCHAR(255),
    show_type VARCHAR(20),
    director VARCHAR(255),
    release_year INTEGER,
    rating VARCHAR(20),
    description TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT s.id, s.title, s.show_type, s.director, s.release_year, s.rating, s.description
    FROM shows s
    INNER JOIN show_genres sg ON s.id = sg.show_id
    INNER JOIN genres g ON sg.genre_id = g.id
    WHERE LOWER(g.name) = LOWER(p_genre_name)
    ORDER BY s.title;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_genre_statistics()
RETURNS TABLE (
    genre_name VARCHAR(100),
    total_shows BIGINT,
    movies_count BIGINT,
    tv_shows_count BIGINT,
    avg_release_year NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        g.name AS genre_name,
        COUNT(s.id) AS total_shows,
        COUNT(CASE WHEN s.show_type = 'Movie' THEN 1 END) AS movies_count,
        COUNT(CASE WHEN s.show_type = 'TV Show' THEN 1 END) AS tv_shows_count,
        ROUND(AVG(s.release_year), 0) AS avg_release_year
    FROM genres g
    LEFT JOIN show_genres sg ON g.id = sg.genre_id
    LEFT JOIN shows s ON sg.show_id = s.id
    GROUP BY g.id, g.name
    ORDER BY total_shows DESC;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION add_genre_to_show(p_show_id INTEGER, p_genre_id INTEGER)
RETURNS BOOLEAN AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM shows WHERE id = p_show_id) THEN
        RAISE EXCEPTION 'Show with id % does not exist', p_show_id;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM genres WHERE id = p_genre_id) THEN
        RAISE EXCEPTION 'Genre with id % does not exist', p_genre_id;
    END IF;
    INSERT INTO show_genres (show_id, genre_id)
    VALUES (p_show_id, p_genre_id)
    ON CONFLICT (show_id, genre_id) DO NOTHING;
    RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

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
    FOR EACH ROW EXECUTE FUNCTION audit_shows_changes();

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
    FOR EACH ROW EXECUTE FUNCTION update_timestamp();

DROP TRIGGER IF EXISTS trg_update_users_timestamp ON users;
CREATE TRIGGER trg_update_users_timestamp
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_timestamp();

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
    FOR EACH ROW EXECUTE FUNCTION normalize_show_title();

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
    FOR EACH ROW EXECUTE FUNCTION audit_genres_changes();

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

INSERT INTO genres (name, description) VALUES
    ('Action', 'Films et séries avec des scènes d''action intenses'),
    ('Adventure', 'Histoires d''exploration et de découverte'),
    ('Animation', 'Contenus animés pour tous les âges'),
    ('Comedy', 'Contenus humoristiques et légers'),
    ('Crime', 'Intrigues criminelles et enquêtes'),
    ('Documentary', 'Documentaires et contenus éducatifs'),
    ('Drama', 'Drames émotionnels et histoires profondes'),
    ('Family', 'Contenus adaptés à toute la famille'),
    ('Fantasy', 'Mondes imaginaires et magie'),
    ('Horror', 'Films et séries d''horreur'),
    ('Mystery', 'Intrigues mystérieuses et suspense'),
    ('Romance', 'Histoires d''amour et relations'),
    ('Sci-Fi', 'Science-fiction et futurisme'),
    ('Thriller', 'Suspense et tension'),
    ('War', 'Films et séries de guerre'),
    ('Western', 'L''Ouest américain et cowboys'),
    ('Musical', 'Comédies musicales et concerts'),
    ('Biography', 'Biographies et histoires vraies'),
    ('Sport', 'Contenus sportifs'),
    ('Kids', 'Programmes pour enfants')
ON CONFLICT (name) DO NOTHING;

INSERT INTO shows (title, show_type, director, cast_members, country, date_added, release_year, rating, duration, description) VALUES
    ('Stranger Things', 'TV Show', 'The Duffer Brothers', 'Millie Bobby Brown, Finn Wolfhard, Winona Ryder, David Harbour', 'United States', '2016-07-15', 2016, 'TV-14', '4 Seasons', 'When a young boy vanishes, a small town uncovers a mystery involving secret experiments, terrifying supernatural forces and one strange little girl.'),
    ('The Crown', 'TV Show', 'Peter Morgan', 'Claire Foy, Olivia Colman, Imelda Staunton, Matt Smith', 'United Kingdom', '2016-11-04', 2016, 'TV-MA', '6 Seasons', 'This drama follows the political rivalries and romance of Queen Elizabeth II''s reign and the events that shaped the second half of the 20th century.'),
    ('Money Heist', 'TV Show', 'Álex Pina', 'Úrsula Corberó, Álvaro Morte, Itziar Ituño, Pedro Alonso', 'Spain', '2017-05-02', 2017, 'TV-MA', '5 Seasons', 'Eight thieves take hostages and lock themselves in the Royal Mint of Spain as a criminal mastermind manipulates the police to carry out his plan.'),
    ('The Witcher', 'TV Show', 'Lauren Schmidt Hissrich', 'Henry Cavill, Anya Chalotra, Freya Allan, Joey Batey', 'United States', '2019-12-20', 2019, 'TV-MA', '3 Seasons', 'Geralt of Rivia, a mutated monster-hunter for hire, journeys toward his destiny in a turbulent world where people often prove more wicked than beasts.'),
    ('Squid Game', 'TV Show', 'Hwang Dong-hyuk', 'Lee Jung-jae, Park Hae-soo, Wi Ha-joon, Jung Ho-yeon', 'South Korea', '2021-09-17', 2021, 'TV-MA', '1 Season', 'Hundreds of cash-strapped players accept a strange invitation to compete in children''s games for a tempting prize, but the stakes are life and death.'),
    ('Wednesday', 'TV Show', 'Tim Burton', 'Jenna Ortega, Gwendoline Christie, Riki Lindhome, Jamie McShane', 'United States', '2022-11-23', 2022, 'TV-14', '1 Season', 'Smart, sarcastic and a little dead inside, Wednesday Addams investigates a murder spree while making new friends and foes at Nevermore Academy.'),
    ('Narcos', 'TV Show', 'Chris Brancato', 'Wagner Moura, Boyd Holbrook, Pedro Pascal, Joanna Christie', 'United States', '2015-08-28', 2015, 'TV-MA', '3 Seasons', 'The true story of Colombia''s infamously violent and powerful drug cartels fuels this riveting series that chronicles the rise and fall of Pablo Escobar.'),
    ('Black Mirror', 'TV Show', 'Charlie Brooker', 'Various', 'United Kingdom', '2011-12-04', 2011, 'TV-MA', '6 Seasons', 'This sci-fi anthology series explores a twisted, high-tech near-future where humanity''s greatest innovations collide with its darkest instincts.'),
    ('The Queen''s Gambit', 'TV Show', 'Scott Frank', 'Anya Taylor-Joy, Bill Camp, Marielle Heller, Thomas Brodie-Sangster', 'United States', '2020-10-23', 2020, 'TV-MA', '1 Season', 'In a 1950s orphanage, a young girl reveals an astonishing talent for chess and begins an unlikely journey to stardom while grappling with addiction.'),
    ('Bridgerton', 'TV Show', 'Chris Van Dusen', 'Phoebe Dynevor, Regé-Jean Page, Jonathan Bailey, Simone Ashley', 'United States', '2020-12-25', 2020, 'TV-MA', '3 Seasons', 'The eight close-knit siblings of the Bridgerton family look for love and happiness in London high society.'),
    ('Don''t Look Up', 'Movie', 'Adam McKay', 'Leonardo DiCaprio, Jennifer Lawrence, Meryl Streep, Cate Blanchett', 'United States', '2021-12-24', 2021, 'R', '138 min', 'Two low-level astronomers must go on a giant media tour to warn mankind of an approaching comet that will destroy planet Earth.'),
    ('Red Notice', 'Movie', 'Rawson Marshall Thurber', 'Dwayne Johnson, Ryan Reynolds, Gal Gadot', 'United States', '2021-11-12', 2021, 'PG-13', '118 min', 'An FBI profiler pursuing the world''s most wanted art thief becomes his reluctant partner in crime to catch an elusive crook who''s always one step ahead.'),
    ('Glass Onion: A Knives Out Mystery', 'Movie', 'Rian Johnson', 'Daniel Craig, Edward Norton, Janelle Monáe, Kathryn Hahn', 'United States', '2022-12-23', 2022, 'PG-13', '139 min', 'World-famous detective Benoit Blanc heads to Greece to peel back the layers of a mystery involving a new cast of colorful suspects.'),
    ('All Quiet on the Western Front', 'Movie', 'Edward Berger', 'Felix Kammerer, Albrecht Schuch, Aaron Hilmer', 'Germany', '2022-10-28', 2022, 'R', '148 min', 'A young German soldier''s terrifying experiences and disillusionment in the trenches of World War I.'),
    ('The Adam Project', 'Movie', 'Shawn Levy', 'Ryan Reynolds, Walker Scobell, Mark Ruffalo, Jennifer Garner', 'United States', '2022-03-11', 2022, 'PG-13', '106 min', 'A time-traveling pilot teams up with his younger self and his late father to come to terms with his past while saving the future.'),
    ('Extraction', 'Movie', 'Sam Hargrave', 'Chris Hemsworth, Rudhraksh Jaiswal, Randeep Hooda', 'United States', '2020-04-24', 2020, 'R', '116 min', 'A hardened mercenary''s mission becomes a soul-searching race to survive when he''s sent into Bangladesh to rescue a drug lord''s kidnapped son.'),
    ('The Irishman', 'Movie', 'Martin Scorsese', 'Robert De Niro, Al Pacino, Joe Pesci, Harvey Keitel', 'United States', '2019-11-27', 2019, 'R', '209 min', 'Hit man Frank Sheeran looks back at the secrets he kept as a loyal member of the Bufalino crime family in this acclaimed film from Martin Scorsese.'),
    ('Marriage Story', 'Movie', 'Noah Baumbach', 'Adam Driver, Scarlett Johansson, Laura Dern', 'United States', '2019-12-06', 2019, 'R', '136 min', 'A stage director and his actor wife struggle through a grueling, coast-to-coast divorce that pushes them to their personal and creative extremes.'),
    ('Roma', 'Movie', 'Alfonso Cuarón', 'Yalitza Aparicio, Marina de Tavira, Diego Cortina Autrey', 'Mexico', '2018-12-14', 2018, 'R', '135 min', 'In 1970s Mexico City, two domestic workers help a mother of four while her husband is away for an extended period of time.'),
    ('Bird Box', 'Movie', 'Susanne Bier', 'Sandra Bullock, Trevante Rhodes, John Malkovich', 'United States', '2018-12-21', 2018, 'R', '124 min', 'Five years after an ominous unseen presence drives most of society to suicide, a mother and her two children make a desperate bid to reach safety.');

INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Stranger Things' AND g.name = 'Sci-Fi';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Stranger Things' AND g.name = 'Horror';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Stranger Things' AND g.name = 'Drama';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'The Crown' AND g.name = 'Drama';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'The Crown' AND g.name = 'Biography';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Money Heist' AND g.name = 'Action';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Money Heist' AND g.name = 'Crime';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Money Heist' AND g.name = 'Thriller';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'The Witcher' AND g.name = 'Fantasy';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'The Witcher' AND g.name = 'Action';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'The Witcher' AND g.name = 'Adventure';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Squid Game' AND g.name = 'Thriller';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Squid Game' AND g.name = 'Drama';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Squid Game' AND g.name = 'Mystery';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Wednesday' AND g.name = 'Comedy';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Wednesday' AND g.name = 'Mystery';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Wednesday' AND g.name = 'Fantasy';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Narcos' AND g.name = 'Crime';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Narcos' AND g.name = 'Drama';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Narcos' AND g.name = 'Biography';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Black Mirror' AND g.name = 'Sci-Fi';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Black Mirror' AND g.name = 'Thriller';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Black Mirror' AND g.name = 'Drama';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'The Queen''s Gambit' AND g.name = 'Drama';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Bridgerton' AND g.name = 'Drama';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Bridgerton' AND g.name = 'Romance';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Don''t Look Up' AND g.name = 'Comedy';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Don''t Look Up' AND g.name = 'Sci-Fi';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Red Notice' AND g.name = 'Action';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Red Notice' AND g.name = 'Comedy';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Glass Onion: A Knives Out Mystery' AND g.name = 'Mystery';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Glass Onion: A Knives Out Mystery' AND g.name = 'Comedy';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Glass Onion: A Knives Out Mystery' AND g.name = 'Crime';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'All Quiet On The Western Front' AND g.name = 'War';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'All Quiet On The Western Front' AND g.name = 'Drama';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'The Adam Project' AND g.name = 'Sci-Fi';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'The Adam Project' AND g.name = 'Action';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'The Adam Project' AND g.name = 'Adventure';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Extraction' AND g.name = 'Action';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Extraction' AND g.name = 'Thriller';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'The Irishman' AND g.name = 'Crime';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'The Irishman' AND g.name = 'Drama';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'The Irishman' AND g.name = 'Biography';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Marriage Story' AND g.name = 'Drama';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Marriage Story' AND g.name = 'Romance';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Roma' AND g.name = 'Drama';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Bird Box' AND g.name = 'Horror';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Bird Box' AND g.name = 'Thriller';
INSERT INTO show_genres (show_id, genre_id) SELECT s.id, g.id FROM shows s, genres g WHERE s.title = 'Bird Box' AND g.name = 'Sci-Fi';

INSERT INTO users (username, email, hashed_password, is_active, is_admin) VALUES
    ('admin', 'admin@netflix-api.com', '$2b$12$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', TRUE, TRUE)
ON CONFLICT (username) DO NOTHING;
