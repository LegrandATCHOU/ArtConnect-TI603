-- ============================================================
--  ArtConnect — Scripts de test des transactions
--  Cours : TI603 Bases de Données 2 — EFREI Paris
--  Étape 3 : Scénarios transactionnels complexes
-- ============================================================

USE artconnect;

-- ============================================================
-- SCÉNARIO 1 : Inscription atomique d'un membre à plusieurs ateliers
-- Si un seul atelier est complet ou introuvable, TOUT est annulé
-- ============================================================
CALL sp_bulk_register_member(2, '3,4,6', @success, @errors);
SELECT @success AS inscriptions_reussies, @errors AS messages;

-- Version manuelle équivalente (rollback sur erreur)
START TRANSACTION;
    INSERT INTO booking (workshop_id, member_id, payment_status)
    VALUES (3, 2, 'PENDING');

    INSERT INTO booking (workshop_id, member_id, payment_status)
    VALUES (4, 2, 'PENDING');

    INSERT INTO booking (workshop_id, member_id, payment_status)
    VALUES (6, 2, 'PENDING');
    -- Si aucune erreur :
COMMIT;

-- ============================================================
-- SCÉNARIO 2 : Création d'une exposition avec ses œuvres (atomique)
-- Si une œuvre n'existe pas, l'exposition entière est annulée
-- ============================================================
CALL sp_create_exhibition_with_artworks(
    'Automne Artistique',    -- titre
    '2025-10-01',            -- début
    '2025-12-15',            -- fin
    1,                       -- galerie
    'Sophie Marchand',       -- curateur
    'Saisons et lumières',   -- thème
    '1,2,7',                 -- IDs des œuvres
    @new_exh_id
);
SELECT @new_exh_id AS nouvel_id_exposition;
SELECT * FROM v_upcoming_exhibitions WHERE id = @new_exh_id;

-- ============================================================
-- SCÉNARIO 3 : Annulation d'une réservation + libération de place
-- (avec gestion de verrou pour éviter les concurrences)
-- ============================================================
START TRANSACTION;
    SELECT id, payment_status
    FROM booking
    WHERE id = 1
    FOR UPDATE;

    UPDATE booking
    SET payment_status = 'CANCELLED'
    WHERE id = 1;

    -- Vérifier l'audit automatique (trigger trg_after_booking_update)
COMMIT;
SELECT * FROM event_audit ORDER BY created_at DESC LIMIT 5;

-- ============================================================
-- SCÉNARIO 4 : Test du trigger de capacité maximale
-- Tenter de dépasser la capacité d'un atelier (doit lever une erreur)
-- ============================================================
-- D'abord, voir l'état actuel de l'atelier 1 (max 8 places)
SELECT * FROM v_workshop_availability WHERE id = 1;

-- Insérer jusqu'à remplir l'atelier (transaction avec savepoint)
START TRANSACTION;
    SAVEPOINT before_insert;

    -- Ce INSERT doit ÉCHOUER si l'atelier est complet (trigger trg_before_booking_insert)
    INSERT INTO booking (workshop_id, member_id, payment_status)
    VALUES (1, 8, 'PENDING');

    -- Si erreur levée par le trigger, revenir au savepoint
    -- ROLLBACK TO SAVEPOINT before_insert;
COMMIT;

-- ============================================================
-- SCÉNARIO 5 : Vente d'une œuvre (mise à jour atomique statut + audit)
-- ============================================================
START TRANSACTION;
    -- Vérifier que l'œuvre est bien à vendre
    SELECT id, title, status FROM artwork WHERE id = 1 FOR UPDATE;

    -- Marquer comme vendue
    UPDATE artwork SET status = 'SOLD' WHERE id = 1 AND status = 'FOR_SALE';

    -- Retirer de toutes les expositions actives
    DELETE FROM exhibition_artwork WHERE artwork_id = 1;

    -- Logger l'opération
    INSERT INTO event_audit (table_name, operation, record_id, description)
    VALUES ('artwork', 'UPDATE', 1, 'Œuvre vendue et retirée des expositions actives.');
COMMIT;

-- Vérification finale
SELECT title, status FROM artwork WHERE id = 1;

-- ============================================================
-- SCÉNARIO 6 : Test des vues et fonctions
-- ============================================================
-- Résumé des artistes
SELECT * FROM v_artist_summary ORDER BY artwork_count DESC;

-- Catalogue œuvres enrichi
SELECT title, artist_name, price, status, avg_rating, tags
FROM v_artwork_catalog ORDER BY avg_rating DESC;

-- Disponibilité des ateliers
SELECT title, instructor_name, confirmed_bookings, available_spots, fill_rate_pct
FROM v_workshop_availability ORDER BY fill_rate_pct DESC;

-- Expositions à venir
SELECT exhibition_title, start_date, gallery_name, artwork_count
FROM v_upcoming_exhibitions;

-- Utilisation des fonctions
SELECT
    a.name               AS artiste,
    fn_artist_revenue(a.id) AS chiffre_affaires_eur
FROM artist a
ORDER BY chiffre_affaires_eur DESC;

SELECT
    w.title                                    AS atelier,
    fn_workshop_participant_count(w.id)        AS participants_confirmes,
    fn_can_book(w.id, 1)                       AS membre_1_peut_inscrire
FROM workshop w;

