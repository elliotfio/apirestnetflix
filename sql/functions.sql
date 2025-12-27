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
        s.id,
        s.title,
        s.show_type,
        s.director,
        s.cast_members,
        s.country,
        s.date_added,
        s.release_year,
        s.rating,
        s.duration,
        s.description,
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
        s.id,
        s.title,
        s.show_type,
        s.director,
        s.release_year,
        s.rating,
        s.description,
        (
            CASE 
                WHEN LOWER(s.title) = LOWER(p_query) THEN 1.0
                WHEN LOWER(s.title) LIKE LOWER(p_query) || '%' THEN 0.8
                WHEN LOWER(s.title) LIKE '%' || LOWER(p_query) || '%' THEN 0.6
                WHEN LOWER(s.description) LIKE '%' || LOWER(p_query) || '%' THEN 0.4
                ELSE 0.2
            END
        )::REAL AS relevance
    FROM shows s
    WHERE 
        LOWER(s.title) LIKE '%' || LOWER(p_query) || '%'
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
    INSERT INTO shows (
        title, show_type, director, cast_members, country,
        date_added, release_year, rating, duration, description
    ) VALUES (
        p_title, p_show_type, p_director, p_cast_members, p_country,
        p_date_added, p_release_year, p_rating, p_duration, p_description
    )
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
    
    IF NOT v_exists THEN
        RETURN FALSE;
    END IF;
    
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
    SELECT 
        s.id,
        s.title,
        s.show_type,
        s.director,
        s.release_year,
        s.rating,
        s.description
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
