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
