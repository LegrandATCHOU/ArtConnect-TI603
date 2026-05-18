-- ============================================================
--  ArtConnect — Script d'attribution des disciplines
--  À exécuter dans phpMyAdmin sur la base artconnect
-- ============================================================
USE artconnect;

-- Vider les tables de liaison existantes
DELETE FROM member_discipline;
DELETE FROM artist_discipline;

-- ============================================================
-- DISCIPLINES DES ARTISTES
-- ============================================================
-- Clara Voss (id=1) → Peinture(1), Dessin(7)
-- Marc Lejeune (id=2) → Sculpture(2), Céramique(5)
-- Inès Khalid (id=3) → Photographie(3)
-- Raphaël Coudert (id=4) → Musique(4)
-- Amina Bousser (id=5) → Art numérique(8), Photographie(3)
-- Louis Garnier (id=6) → Gravure(6), Dessin(7)

INSERT INTO artist_discipline (artist_id, discipline_id) VALUES
  (1, 1), (1, 7),
  (2, 2), (2, 5),
  (3, 3),
  (4, 4),
  (5, 8), (5, 3),
  (6, 6), (6, 7);

-- ============================================================
-- DISCIPLINES DES MEMBRES
-- ============================================================
-- Julie Moreau    → Peinture, Photographie
-- Théo Dupont     → Musique, Art numérique
-- Camille Roux    → Peinture, Sculpture
-- Sébastien Park  → Art numérique
-- Naomi Benali    → Photographie, Gravure
-- Arthur Leroy    → Dessin
-- Fatima Ouhmed   → Céramique, Sculpture
-- Hugo Vernant    → Musique, Art numérique

INSERT INTO member_discipline (member_id, discipline_id)
SELECT cm.id, d.id FROM community_member cm, discipline d
WHERE (cm.name = 'Julie Moreau'   AND d.name IN ('Peinture', 'Photographie'))
   OR (cm.name = 'Théo Dupont'    AND d.name IN ('Musique', 'Art numérique'))
   OR (cm.name = 'Camille Roux'   AND d.name IN ('Peinture', 'Sculpture'))
   OR (cm.name = 'Sébastien Park' AND d.name IN ('Art numérique'))
   OR (cm.name = 'Naomi Benali'   AND d.name IN ('Photographie', 'Gravure'))
   OR (cm.name = 'Arthur Leroy'   AND d.name IN ('Dessin'))
   OR (cm.name = 'Fatima Ouhmed'  AND d.name IN ('Céramique', 'Sculpture'))
   OR (cm.name = 'Hugo Vernant'   AND d.name IN ('Musique', 'Art numérique'));

-- Vérification
SELECT cm.name, GROUP_CONCAT(d.name SEPARATOR ', ') AS disciplines
FROM community_member cm
LEFT JOIN member_discipline md ON md.member_id = cm.id
LEFT JOIN discipline d ON d.id = md.discipline_id
GROUP BY cm.id, cm.name
ORDER BY cm.name;
