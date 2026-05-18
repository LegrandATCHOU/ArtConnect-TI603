-- ============================================================
--  ArtConnect — Objets BD avancés
--  Cours : TI603 Bases de Données 2 — EFREI Paris
--  Étape 3 : Vues, Index, Triggers, Procédures stockées
-- ============================================================

USE artconnect;

-- ============================================================
--  SECTION 1 : INDEX
-- ============================================================

-- IDX 1 : Accélère les recherches d'œuvres par artiste (jointure fréquente)
CREATE INDEX idx_artwork_artist ON artwork(artist_id);

-- IDX 2 : Accélère les recherches d'expositions par galerie
CREATE INDEX idx_exhibition_gallery ON exhibition(gallery_id);

-- IDX 3 : Accélère les recherches de réservations par atelier
CREATE INDEX idx_booking_workshop ON booking(workshop_id);

-- IDX 4 : Accélère les recherches de réservations par membre
CREATE INDEX idx_booking_member ON booking(member_id);

-- IDX 5 : Accélère les filtres sur le statut d'une œuvre (FOR_SALE, SOLD, EXHIBITED)
CREATE INDEX idx_artwork_status ON artwork(status);

-- IDX 6 : Accélère les recherches d'artistes par ville (filtre géographique)
CREATE INDEX idx_artist_city ON artist(city);

-- IDX 7 : Accélère la récupération des avis par œuvre
CREATE INDEX idx_review_artwork ON review(artwork_id);

-- ============================================================
--  SECTION 2 : VUES
-- ============================================================

-- VUE 1 : Résumé des artistes avec nombre d'œuvres et de disciplines
CREATE OR REPLACE VIEW v_artist_summary AS
SELECT
    a.id,
    a.name                                          AS artist_name,
    a.city,
    a.is_active,
    COUNT(DISTINCT aw.id)                           AS artwork_count,
    COUNT(DISTINCT ad.discipline_id)                AS discipline_count,
    GROUP_CONCAT(DISTINCT d.name ORDER BY d.name SEPARATOR ', ') AS disciplines,
    SUM(CASE WHEN aw.status = 'FOR_SALE' THEN 1 ELSE 0 END)      AS artworks_for_sale,
    SUM(CASE WHEN aw.status = 'SOLD'     THEN 1 ELSE 0 END)      AS artworks_sold
FROM artist a
LEFT JOIN artwork       aw ON aw.artist_id    = a.id
LEFT JOIN artist_discipline ad ON ad.artist_id = a.id
LEFT JOIN discipline    d  ON d.id            = ad.discipline_id
GROUP BY a.id, a.name, a.city, a.is_active;

-- VUE 2 : Expositions à venir avec infos galerie (sécurité : masque contact_phone)
CREATE OR REPLACE VIEW v_upcoming_exhibitions AS
SELECT
    e.id,
    e.title                    AS exhibition_title,
    e.start_date,
    e.end_date,
    e.theme,
    e.curator_name,
    g.name                     AS gallery_name,
    g.address                  AS gallery_address,
    g.opening_hours,
    g.rating                   AS gallery_rating,
    COUNT(ea.artwork_id)       AS artwork_count
FROM exhibition e
JOIN gallery g              ON g.id = e.gallery_id
LEFT JOIN exhibition_artwork ea ON ea.exhibition_id = e.id
WHERE e.end_date >= CURRENT_DATE
GROUP BY e.id, e.title, e.start_date, e.end_date, e.theme, e.curator_name,
         g.name, g.address, g.opening_hours, g.rating
ORDER BY e.start_date;

-- VUE 3 : Ateliers avec taux de remplissage
CREATE OR REPLACE VIEW v_workshop_availability AS
SELECT
    w.id,
    w.title,
    w.date,
    w.level,
    w.price,
    w.location,
    a.name                      AS instructor_name,
    w.max_participants,
    COUNT(b.id)                 AS confirmed_bookings,
    w.max_participants - COUNT(b.id) AS available_spots,
    ROUND(COUNT(b.id) * 100.0 / w.max_participants, 1) AS fill_rate_pct
FROM workshop w
JOIN artist a ON a.id = w.instructor_id
LEFT JOIN booking b ON b.workshop_id = w.id AND b.payment_status != 'CANCELLED'
GROUP BY w.id, w.title, w.date, w.level, w.price, w.location,
         a.name, w.max_participants
ORDER BY w.date;

-- VUE 4 : Catalogue œuvres enrichi (simplifie les requêtes de l'application)
CREATE OR REPLACE VIEW v_artwork_catalog AS
SELECT
    aw.id,
    aw.title,
    aw.type,
    aw.medium,
    aw.price,
    aw.status,
    aw.creation_year,
    a.name                      AS artist_name,
    a.city                      AS artist_city,
    ROUND(AVG(r.rating), 1)    AS avg_rating,
    COUNT(DISTINCT r.id)        AS review_count,
    GROUP_CONCAT(DISTINCT t.name ORDER BY t.name SEPARATOR ', ') AS tags
FROM artwork aw
JOIN artist a ON a.id = aw.artist_id
LEFT JOIN review r ON r.artwork_id = aw.id
LEFT JOIN artwork_tag_map atm ON atm.artwork_id = aw.id
LEFT JOIN artwork_tag t ON t.id = atm.tag_id
GROUP BY aw.id, aw.title, aw.type, aw.medium, aw.price, aw.status,
         aw.creation_year, a.name, a.city;

-- ============================================================
--  SECTION 3 : TRIGGERS
-- ============================================================

DELIMITER $$

-- TRIGGER 1 : Vérifier que max_participants n'est pas dépassé avant une réservation
CREATE TRIGGER trg_before_booking_insert
BEFORE INSERT ON booking
FOR EACH ROW
BEGIN
    DECLARE v_max   INT;
    DECLARE v_count INT;
    SELECT max_participants INTO v_max FROM workshop WHERE id = NEW.workshop_id;
    SELECT COUNT(*) INTO v_count FROM booking
    WHERE workshop_id = NEW.workshop_id AND payment_status != 'CANCELLED';
    IF v_count >= v_max THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Inscription impossible : l atelier est complet.';
    END IF;
END$$

-- TRIGGER 2 : Vérifier la cohérence des dates d'exposition (start < end)
CREATE TRIGGER trg_before_exhibition_insert
BEFORE INSERT ON exhibition
FOR EACH ROW
BEGIN
    IF NEW.end_date <= NEW.start_date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Date de fin doit être postérieure à la date de début.';
    END IF;
END$$

CREATE TRIGGER trg_before_exhibition_update
BEFORE UPDATE ON exhibition
FOR EACH ROW
BEGIN
    IF NEW.end_date <= NEW.start_date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Date de fin doit être postérieure à la date de début.';
    END IF;
END$$

-- TRIGGER 3 : Audit automatique des modifications de réservations
CREATE TRIGGER trg_after_booking_update
AFTER UPDATE ON booking
FOR EACH ROW
BEGIN
    IF OLD.payment_status != NEW.payment_status THEN
        INSERT INTO event_audit (table_name, operation, record_id, description)
        VALUES ('booking', 'UPDATE', NEW.id,
            CONCAT('Statut paiement modifié : ', OLD.payment_status, ' → ', NEW.payment_status,
                   ' | Workshop ID: ', NEW.workshop_id, ' | Member ID: ', NEW.member_id));
    END IF;
END$$

-- TRIGGER 4 : Mettre à jour automatiquement le statut d'une œuvre lors de son ajout à une exposition
CREATE TRIGGER trg_after_exhibition_artwork_insert
AFTER INSERT ON exhibition_artwork
FOR EACH ROW
BEGIN
    UPDATE artwork SET status = 'EXHIBITED'
    WHERE id = NEW.artwork_id AND status = 'FOR_SALE';
END$$

-- TRIGGER 5 : Restaurer le statut FOR_SALE quand une œuvre est retirée d'une exposition
CREATE TRIGGER trg_after_exhibition_artwork_delete
AFTER DELETE ON exhibition_artwork
FOR EACH ROW
BEGIN
    DECLARE v_still_exhibited INT;
    SELECT COUNT(*) INTO v_still_exhibited
    FROM exhibition_artwork WHERE artwork_id = OLD.artwork_id;
    IF v_still_exhibited = 0 THEN
        UPDATE artwork SET status = 'FOR_SALE'
        WHERE id = OLD.artwork_id AND status = 'EXHIBITED';
    END IF;
END$$

DELIMITER ;

-- ============================================================
--  SECTION 4 : PROCÉDURES ET FONCTIONS STOCKÉES
-- ============================================================

DELIMITER $$

-- FONCTION 1 : Retourner le nombre de participants confirmés à un atelier
CREATE FUNCTION fn_workshop_participant_count(p_workshop_id INT UNSIGNED)
RETURNS INT
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_count INT;
    SELECT COUNT(*) INTO v_count
    FROM booking
    WHERE workshop_id = p_workshop_id AND payment_status != 'CANCELLED';
    RETURN v_count;
END$$

-- FONCTION 2 : Calculer le chiffre d'affaires d'un artiste (œuvres vendues)
CREATE FUNCTION fn_artist_revenue(p_artist_id INT UNSIGNED)
RETURNS DECIMAL(12,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_revenue DECIMAL(12,2);
    SELECT COALESCE(SUM(price), 0.00) INTO v_revenue
    FROM artwork
    WHERE artist_id = p_artist_id AND status = 'SOLD';
    RETURN v_revenue;
END$$

-- FONCTION 3 : Vérifier si un membre peut encore s'inscrire à un atelier
CREATE FUNCTION fn_can_book(p_workshop_id INT UNSIGNED, p_member_id INT UNSIGNED)
RETURNS BOOLEAN
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_max    INT;
    DECLARE v_count  INT;
    DECLARE v_exists INT;
    -- Vérifier si déjà inscrit
    SELECT COUNT(*) INTO v_exists FROM booking
    WHERE workshop_id = p_workshop_id AND member_id = p_member_id
      AND payment_status != 'CANCELLED';
    IF v_exists > 0 THEN RETURN FALSE; END IF;
    -- Vérifier la capacité
    SELECT max_participants INTO v_max FROM workshop WHERE id = p_workshop_id;
    SELECT fn_workshop_participant_count(p_workshop_id) INTO v_count;
    RETURN v_count < v_max;
END$$

-- PROCÉDURE 1 : Créer un atelier et inscrire automatiquement l'instructeur-artiste (s'il est aussi membre)
CREATE PROCEDURE sp_create_workshop_and_register(
    IN p_title          VARCHAR(255),
    IN p_date           DATETIME,
    IN p_duration       INT,
    IN p_max            INT,
    IN p_price          DECIMAL(8,2),
    IN p_location       VARCHAR(255),
    IN p_description    TEXT,
    IN p_level          VARCHAR(20),
    IN p_instructor_id  INT UNSIGNED,
    OUT p_workshop_id   INT UNSIGNED
)
BEGIN
    DECLARE v_member_id INT UNSIGNED DEFAULT NULL;
    DECLARE v_instructor_email VARCHAR(255);

    START TRANSACTION;
    -- Insérer l'atelier
    INSERT INTO workshop (title, date, duration_minutes, max_participants, price, location, description, level, instructor_id)
    VALUES (p_title, p_date, p_duration, p_max, p_price, p_location, p_description, p_level, p_instructor_id);
    SET p_workshop_id = LAST_INSERT_ID();

    -- Chercher si l'instructeur a aussi un compte membre (même email)
    SELECT contact_email INTO v_instructor_email FROM artist WHERE id = p_instructor_id;
    SELECT id INTO v_member_id FROM community_member WHERE email = v_instructor_email LIMIT 1;

    IF v_member_id IS NOT NULL THEN
        INSERT IGNORE INTO booking (workshop_id, member_id, payment_status)
        VALUES (p_workshop_id, v_member_id, 'PAID');
    END IF;

    COMMIT;
END$$

-- PROCÉDURE 2 : Inscrire un membre à plusieurs ateliers (transaction atomique)
CREATE PROCEDURE sp_bulk_register_member(
    IN p_member_id    INT UNSIGNED,
    IN p_workshop_ids TEXT,       -- liste d'IDs séparés par des virgules
    OUT p_success     INT,
    OUT p_errors      TEXT
)
BEGIN
    DECLARE v_done    INT DEFAULT 0;
    DECLARE v_ws_id   INT UNSIGNED;
    DECLARE v_pos     INT;
    DECLARE v_list    TEXT;
    DECLARE v_errors  TEXT DEFAULT '';
    DECLARE v_success INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_success = -1;
        SET p_errors  = 'Erreur critique : transaction annulée.';
    END;

    START TRANSACTION;

    SET v_list = p_workshop_ids;
    WHILE LENGTH(v_list) > 0 DO
        SET v_pos = LOCATE(',', v_list);
        IF v_pos = 0 THEN
            SET v_ws_id = CAST(TRIM(v_list) AS UNSIGNED);
            SET v_list  = '';
        ELSE
            SET v_ws_id = CAST(TRIM(SUBSTRING(v_list, 1, v_pos - 1)) AS UNSIGNED);
            SET v_list  = SUBSTRING(v_list, v_pos + 1);
        END IF;

        IF fn_can_book(v_ws_id, p_member_id) THEN
            INSERT INTO booking (workshop_id, member_id, payment_status)
            VALUES (v_ws_id, p_member_id, 'PENDING');
            SET v_success = v_success + 1;
        ELSE
            SET v_errors = CONCAT(v_errors, 'Atelier ', v_ws_id, ' non disponible. ');
        END IF;
    END WHILE;

    COMMIT;
    SET p_success = v_success;
    SET p_errors  = IF(v_errors = '', 'Aucune erreur.', v_errors);
END$$

-- PROCÉDURE 3 : Créer une exposition avec ses œuvres associées
CREATE PROCEDURE sp_create_exhibition_with_artworks(
    IN p_title       VARCHAR(255),
    IN p_start       DATE,
    IN p_end         DATE,
    IN p_gallery_id  INT UNSIGNED,
    IN p_curator     VARCHAR(150),
    IN p_theme       VARCHAR(150),
    IN p_artwork_ids TEXT,
    OUT p_exh_id     INT UNSIGNED
)
BEGIN
    DECLARE v_artwork_id INT UNSIGNED;
    DECLARE v_pos        INT;
    DECLARE v_list       TEXT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_exh_id = 0;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO exhibition (title, start_date, end_date, gallery_id, curator_name, theme)
    VALUES (p_title, p_start, p_end, p_gallery_id, p_curator, p_theme);
    SET p_exh_id = LAST_INSERT_ID();

    SET v_list = p_artwork_ids;
    WHILE LENGTH(v_list) > 0 DO
        SET v_pos = LOCATE(',', v_list);
        IF v_pos = 0 THEN
            SET v_artwork_id = CAST(TRIM(v_list) AS UNSIGNED);
            SET v_list       = '';
        ELSE
            SET v_artwork_id = CAST(TRIM(SUBSTRING(v_list, 1, v_pos - 1)) AS UNSIGNED);
            SET v_list       = SUBSTRING(v_list, v_pos + 1);
        END IF;
        INSERT INTO exhibition_artwork (exhibition_id, artwork_id)
        VALUES (p_exh_id, v_artwork_id);
    END WHILE;

    COMMIT;
END$$

DELIMITER ;

-- ============================================================
--  SECTION 5 : GESTION DES DROITS (exemples)
-- ============================================================
-- Création d'un utilisateur en lecture seule (frontend public)
-- CREATE USER IF NOT EXISTS 'artconnect_reader'@'localhost' IDENTIFIED BY 'ReadOnly2024!';
-- GRANT SELECT ON artconnect.v_artist_summary         TO 'artconnect_reader'@'localhost';
-- GRANT SELECT ON artconnect.v_upcoming_exhibitions   TO 'artconnect_reader'@'localhost';
-- GRANT SELECT ON artconnect.v_artwork_catalog        TO 'artconnect_reader'@'localhost';
-- GRANT SELECT ON artconnect.v_workshop_availability  TO 'artconnect_reader'@'localhost';

-- Utilisateur applicatif (lecture + écriture, sans DROP/ALTER)
-- CREATE USER IF NOT EXISTS 'artconnect_app'@'localhost' IDENTIFIED BY 'AppUser2024!';
-- GRANT SELECT, INSERT, UPDATE, DELETE ON artconnect.* TO 'artconnect_app'@'localhost';

