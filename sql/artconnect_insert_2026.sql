-- ============================================================
--  ArtConnect — Script d'insertion mis à jour (dates 2026)
--  TI603 Bases de Données 2 — EFREI Paris
-- ============================================================

USE artconnect;

-- Vider les tables (ordre FK)
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE review; TRUNCATE TABLE booking; TRUNCATE TABLE exhibition_artwork;
TRUNCATE TABLE artwork_tag_map; TRUNCATE TABLE artist_discipline; TRUNCATE TABLE member_discipline;
TRUNCATE TABLE exhibition; TRUNCATE TABLE workshop; TRUNCATE TABLE community_member;
TRUNCATE TABLE artwork; TRUNCATE TABLE artwork_tag; TRUNCATE TABLE gallery;
TRUNCATE TABLE artist; TRUNCATE TABLE discipline;
SET FOREIGN_KEY_CHECKS = 1;

-- DISCIPLINES
INSERT INTO discipline (name) VALUES
  ('Peinture'),('Sculpture'),('Photographie'),('Musique'),
  ('Céramique'),('Gravure'),('Dessin'),('Art numérique');

-- GALLERIES
INSERT INTO gallery (name, address, owner_name, opening_hours, contact_phone, rating, website) VALUES
  ('Galerie Lumière',       '12 rue de Rivoli, 75001 Paris',        'Sophie Marchand', 'Mar-Sam 10h-19h', '01 42 00 11 22', 4.8, 'www.galerielumiere.fr'),
  ('Espace Contemporain',   '5 avenue Montaigne, 75008 Paris',      'Thomas Bernard',  'Lun-Ven 9h-18h',  '01 53 00 44 55', 4.5, 'www.espacecontemporain.fr'),
  ('Atelier des Arts',      '88 rue Oberkampf, 75011 Paris',        'Marie Dumont',    'Mer-Dim 11h-20h', '01 43 57 12 30', 4.2, NULL),
  ('Centre Créatif',        '3 place des Vosges, 75004 Paris',      'Luc Fontaine',    'Mar-Dim 10h-18h', '01 42 76 55 00', 4.7, 'www.centrecreatiF.fr'),
  ('La Galerie du Nord',    '22 rue du Faubourg Saint-Antoine, 75012 Paris', 'Emma Renard', 'Jeu-Dim 12h-20h', '01 43 00 22 11', 4.3, NULL);

-- ARTISTS
INSERT INTO artist (name, bio, birth_year, contact_email, phone, city, website, social_media, is_active) VALUES
  ('Clara Voss',       'Peintre expressionniste parisienne, spécialisée dans les portraits urbains.', 1985, 'clara.voss@artconnect.fr',       '06 11 22 33 44', 'Paris',      'www.claravoss.fr',    '@claravoss',     TRUE),
  ('Marc Lejeune',     'Sculpteur contemporain travaillant le métal recyclé et la céramique.',        1979, 'marc.lejeune@artconnect.fr',     '06 55 44 33 22', 'Lyon',       NULL,                   '@marc_sculpt',   TRUE),
  ('Inès Khalid',      'Photographe documentaire, prix Niépce 2022, expose en Europe et au Maghreb.',1991, 'ines.khalid@artconnect.fr',      '06 77 88 99 00', 'Marseille',  'www.ineskhalid.com',  '@ines_khalid',   TRUE),
  ('Raphaël Coudert',  'Musicien-compositeur, mêle jazz et musiques du monde dans ses installations.',1975, 'raphael.coudert@artconnect.fr', '06 20 30 40 50', 'Paris',      NULL,                   '@raphael_music', TRUE),
  ('Amina Bousser',    'Artiste numérique, crée des œuvres interactives et des NFT artistiques.',     1994, 'amina.bousser@artconnect.fr',    '06 99 00 11 22', 'Bordeaux',   'www.aminaart.io',     '@amina_digital', TRUE),
  ('Louis Garnier',    'Graveur et dessinateur, inspiré par la nature et le voyage.',                 1968, 'louis.garnier@artconnect.fr',    '06 33 44 55 66', 'Strasbourg', NULL,                   '@louisgravure',  FALSE),
  ('Sofia Mendes',     'Artiste brésilienne installée à Paris, mêle aquarelle et art abstrait.',      1990, 'sofia.mendes@artconnect.fr',     '06 44 55 66 77', 'Paris',      'www.sofiamendes.art', '@sofia_art',     TRUE),
  ('Karim Driss',      'Photographe de mode et de portrait, collabore avec des marques de luxe.',     1987, 'karim.driss@artconnect.fr',      '06 88 99 00 11', 'Paris',      NULL,                   '@karimdriss',    TRUE);

-- ARTIST_DISCIPLINE
INSERT INTO artist_discipline (artist_id, discipline_id) VALUES
  (1,1),(1,7),(2,2),(2,5),(3,3),(4,4),(5,8),(5,3),(6,6),(6,7),(7,1),(7,7),(8,3),(8,7);

-- ARTWORKS (dates 2026 et récentes)
INSERT INTO artwork (title, creation_year, type, medium, dimensions, description, price, status, artist_id) VALUES
  ('Lumière du soir',          2024, 'Peinture',     'Huile sur toile',    '80x60 cm',  'Portrait au crépuscule dans la rue Mouffetard.',           3500.00, 'FOR_SALE',  1),
  ('L instant bleu',           2025, 'Peinture',     'Acrylique',          '100x80 cm', 'Abstraction inspirée de la Seine au petit matin.',         2800.00, 'EXHIBITED', 1),
  ('Paris en rouge',           2026, 'Peinture',     'Huile sur toile',    '120x90 cm', 'Vue panoramique de Paris sous un ciel rouge au coucher.', 4200.00, 'FOR_SALE',  1),
  ('Mémoire de métal',         2023, 'Sculpture',    'Acier recyclé',      '45x30x20 cm','Assemblage évoquant un visage humain.',                   8500.00, 'FOR_SALE',  2),
  ('Terre cuite #3',           2024, 'Céramique',    'Grès émaillé',       '30x20x20 cm','Vase organique, glaçure bleue et grise.',                 1200.00, 'SOLD',      2),
  ('Formes en équilibre',      2026, 'Sculpture',    'Bronze',             '60x40x30 cm','Abstraction géométrique en bronze patiné.',               6500.00, 'FOR_SALE',  2),
  ('Portraits du Maghreb',     2023, 'Photographie', 'Tirage argentique',  '50x70 cm',  'Série de portraits en noir et blanc sur la culture berbère.',950.00,'FOR_SALE',  3),
  ('Souk en fête',             2022, 'Photographie', 'Impression jet d encre','60x90 cm','Marché à Marrakech sous la lumière zénithale.',           1100.00, 'EXHIBITED', 3),
  ('Regards de femmes',        2026, 'Photographie', 'Tirage Fine Art',    '70x100 cm', 'Série de portraits féminins pris dans 5 pays.',            1800.00, 'FOR_SALE',  3),
  ('Onde sonore I',            2024, 'Art numérique','Impression UV',      '70x70 cm',  'Visualisation d une improvisation jazz.',                  2200.00, 'FOR_SALE',  4),
  ('Pixel Forest',             2025, 'Art numérique','NFT / Impression',   '120x80 cm', 'Forêt générée algorithmiquement.',                         4500.00, 'FOR_SALE',  5),
  ('Glitch City',              2024, 'Art numérique','Impression UV',      '90x60 cm',  'Paysage urbain déstructuré par des effets de glitch.',     3200.00, 'SOLD',      5),
  ('Néon Dreams',              2026, 'Art numérique','Impression UV',      '100x70 cm', 'Paysage nocturne urbain aux couleurs néon saturées.',      3800.00, 'FOR_SALE',  5),
  ('Fougère I',                2022, 'Gravure',      'Eau-forte',          '40x30 cm',  'Étude botanique sur cuivre, édition limitée à 30.',         450.00, 'FOR_SALE',  6),
  ('Aquarelle abstraite #1',   2026, 'Peinture',     'Aquarelle',          '50x40 cm',  'Composition abstraite aux tonalités chaudes et froides.',  1600.00, 'FOR_SALE',  7),
  ('Portrait de Leila',        2025, 'Peinture',     'Aquarelle',          '60x50 cm',  'Portrait en aquarelle d une femme voilée à Paris.',        1900.00, 'SOLD',      7),
  ('Backstage',                2026, 'Photographie', 'Tirage Fine Art',    '80x60 cm',  'Coulisses d un défilé haute couture à Paris.',             2500.00, 'FOR_SALE',  8),
  ('Studio Sessions',          2025, 'Photographie', 'Tirage argentique',  '60x45 cm',  'Portraits de musiciens en studio d enregistrement.',       1400.00, 'EXHIBITED', 8);

-- ARTWORK TAGS
INSERT INTO artwork_tag (name) VALUES
  ('portrait'),('abstrait'),('noir et blanc'),('nature'),('urbain'),
  ('numérique'),('sculpture'),('contemporain'),('série limitée'),('couleur'),
  ('2026'),('paris'),('photographie'),('aquarelle');

INSERT INTO artwork_tag_map (artwork_id, tag_id) VALUES
  (1,1),(1,5),(1,12),(2,2),(2,10),(3,5),(3,12),(3,11),
  (4,7),(4,8),(5,8),(6,7),(6,8),
  (7,1),(7,3),(8,5),(8,10),(9,1),(9,13),(9,11),
  (10,6),(10,2),(11,6),(11,4),(12,6),(12,5),(13,6),(13,5),(13,11),
  (14,4),(14,9),(15,14),(15,2),(15,11),(16,14),(16,1),
  (17,13),(17,12),(17,11),(18,13),(18,1);

-- EXHIBITIONS (dates 2026)
INSERT INTO exhibition (title, start_date, end_date, description, curator_name, theme, gallery_id) VALUES
  ('Lueurs Parisiennes',       '2026-02-01', '2026-03-31', 'Exposition collective sur la lumière dans la ville contemporaine.',  'Sophie Marchand', 'Lumière urbaine',     1),
  ('Matière et Mémoire',       '2026-01-15', '2026-02-28', 'Sculptures et céramiques dialoguant avec l architecture.',           'Thomas Bernard',  'Matière',             2),
  ('Regards Croisés',          '2026-04-10', '2026-06-15', 'Photographies documentaires : regards sur les cultures méditerranéennes.','Marie Dumont','Identité et voyage',  3),
  ('Digital Dreams',           '2026-05-01', '2026-07-31', 'Arts numériques et installations interactives pour le grand public.', 'Amina Bousser',   'Art numérique',       4),
  ('Patrimoine Graphique',     '2026-08-15', '2026-10-30', 'Gravures et dessins anciens et contemporains.',                      'Luc Fontaine',    'Gravure & Dessin',    4),
  ('Paris en Couleurs',        '2026-06-01', '2026-08-31', 'Peintures célébrant Paris à travers les saisons.',                   'Emma Renard',     'Peinture & Ville',    5),
  ('Portraits du Monde',       '2026-09-01', '2026-11-30', 'Photographies de portrait issues de 15 pays différents.',            'Karim Driss',     'Humanité',            5);

INSERT INTO exhibition_artwork (exhibition_id, artwork_id) VALUES
  (1,1),(1,2),(1,8),(2,4),(2,5),(2,6),(3,7),(3,8),(3,9),
  (4,10),(4,11),(4,12),(4,13),(5,14),(6,3),(6,15),(7,9),(7,17),(7,18);

-- COMMUNITY MEMBERS
INSERT INTO community_member (name, email, birth_year, phone, city, membership_type) VALUES
  ('Julie Moreau',    'julie.moreau@mail.fr',     1992, '07 11 22 33 44', 'Paris',      'premium'),
  ('Théo Dupont',     'theo.dupont@mail.fr',      1998, '07 55 44 33 22', 'Lyon',       'free'),
  ('Camille Roux',    'camille.roux@mail.fr',     1987, '07 77 88 99 00', 'Paris',      'premium'),
  ('Sébastien Park',  'sebastien.park@mail.fr',   2000, '07 20 30 40 50', 'Bordeaux',   'free'),
  ('Naomi Benali',    'naomi.benali@mail.fr',     1995, '07 99 00 11 22', 'Marseille',  'premium'),
  ('Arthur Leroy',    'arthur.leroy@mail.fr',     1983, '07 33 44 55 66', 'Paris',      'free'),
  ('Fatima Ouhmed',   'fatima.ouhmed@mail.fr',    1990, '07 12 34 56 78', 'Strasbourg', 'premium'),
  ('Hugo Vernant',    'hugo.vernant@mail.fr',     1997, '07 98 76 54 32', 'Paris',      'free'),
  ('Léa Fontaine',    'lea.fontaine@mail.fr',     1994, '07 23 45 67 89', 'Bordeaux',   'premium'),
  ('Omar Bensouda',   'omar.bensouda@mail.fr',    1989, '07 34 56 78 90', 'Paris',      'free');

INSERT INTO member_discipline (member_id, discipline_id) VALUES
  (1,1),(1,3),(2,4),(2,8),(3,1),(3,2),(4,8),(5,3),(5,6),(6,7),
  (7,5),(7,2),(8,4),(8,8),(9,1),(9,8),(10,3),(10,7);

-- WORKSHOPS (dates 2026)
INSERT INTO workshop (title, date, duration_minutes, max_participants, price, location, description, level, instructor_id) VALUES
  ('Initiation à la peinture acrylique',     '2026-04-12 10:00:00', 180,  8,  45.00, 'Galerie Lumière, Paris',   'Techniques de base, mélanges de couleurs.',                         'beginner',     1),
  ('Portrait en lumière naturelle',          '2026-04-26 14:00:00', 240,  6,  75.00, 'Studio Voss, Paris',       'Atelier avancé sur le portrait peint à l huile.',                   'advanced',     1),
  ('Aquarelle abstraite pour débutants',     '2026-05-10 10:00:00', 180, 10,  50.00, 'Galerie Lumière, Paris',   'Introduction à l aquarelle et à la composition abstraite.',          'beginner',     7),
  ('Modelage céramique débutant',            '2026-05-03 10:00:00', 180, 10,  55.00, 'Atelier des Arts, Paris',  'Façonnage à la main, tournage d initiation.',                        'beginner',     2),
  ('Sculpture sur métal avancé',             '2026-06-14 09:00:00', 360,  6, 120.00, 'Atelier Marc, Lyon',       'Techniques de découpe, soudure et assemblage de métal.',             'advanced',     2),
  ('Photographie de rue',                    '2026-05-17 09:00:00', 300,  8,  90.00, 'Quartier Belleville, Paris','Sortie terrain : composition et lumière naturelle.',                 'intermediate', 3),
  ('Portrait photographique en studio',      '2026-06-21 14:00:00', 240,  8,  80.00, 'Studio Lumière, Paris',    'Maîtriser l éclairage artificiel pour le portrait.',                 'intermediate', 8),
  ('Introduction à l art numérique',        '2026-06-07 14:00:00', 180, 12,  60.00, 'Centre Créatif, Paris',    'Procreate, Stable Diffusion, initiation au design numérique.',       'beginner',     5),
  ('Créer son NFT artistique',               '2026-07-12 14:00:00', 180, 10,  85.00, 'Centre Créatif, Paris',    'De la création à la mise en vente sur une marketplace NFT.',         'intermediate', 5),
  ('Gravure sur linoléum',                   '2026-07-05 10:00:00', 240,  8,  65.00, 'Centre Créatif, Paris',    'Conception du motif, découpe et impression d une série limitée.',    'intermediate', 6);

-- BOOKINGS
INSERT INTO booking (workshop_id, member_id, booking_date, payment_status) VALUES
  (1,1,'2026-03-15 10:30:00','PAID'),(1,3,'2026-03-16 11:00:00','PAID'),(1,6,'2026-03-18 09:15:00','PENDING'),
  (2,1,'2026-03-20 14:00:00','PAID'),(4,7,'2026-03-22 09:00:00','PAID'),(4,3,'2026-03-23 10:00:00','PENDING'),
  (6,5,'2026-04-01 11:00:00','PAID'),(6,2,'2026-04-02 10:00:00','PENDING'),(8,2,'2026-04-10 15:00:00','PAID'),
  (8,4,'2026-04-11 09:00:00','PAID'),(8,9,'2026-04-12 10:00:00','PAID'),(10,5,'2026-04-20 10:00:00','PENDING'),
  (3,1,'2026-04-25 11:00:00','PAID'),(5,3,'2026-05-01 09:00:00','PAID'),(7,8,'2026-05-02 14:00:00','PENDING');

-- REVIEWS
INSERT INTO review (rating, comment, review_date, reviewer_id, artwork_id) VALUES
  (5,'Une œuvre bouleversante, la lumière capturée est sublime.','2026-03-10',1,1),
  (4,'Très belle maîtrise de l acrylique, j adore la composition.','2026-03-12',3,2),
  (5,'Sculpture impressionnante, le travail sur le métal est remarquable.','2026-03-15',7,4),
  (4,'Portraits authentiques et émouvants.','2026-03-20',5,7),
  (5,'Incroyable maîtrise de la photographie couleur. Vibrant !','2026-04-01',1,8),
  (3,'Intéressant mais le format est un peu petit.','2026-04-05',2,10),
  (5,'Pixel Forest est fascinant, je pourrais le regarder des heures.','2026-04-08',4,11),
  (4,'Glitch City est une vision poétique du chaos urbain.','2026-04-10',8,12),
  (5,'Paris en rouge est magistral, les couleurs sont enivrantes.','2026-04-15',9,3),
  (4,'Regards de femmes est une série puissante et émouvante.','2026-04-20',6,9);
