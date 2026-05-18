-- ============================================================
--  ArtConnect — Script de création de la base de données
--  Cours : TI603 Bases de Données 2 — EFREI Paris
--  Étape 2 : Création du schéma relationnel
-- ============================================================

DROP DATABASE IF EXISTS artconnect;
CREATE DATABASE artconnect CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE artconnect;

-- ============================================================
-- 1. DISCIPLINE
-- ============================================================
CREATE TABLE discipline (
    id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL UNIQUE,
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================
-- 2. ARTIST
-- ============================================================
CREATE TABLE artist (
    id             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(150)  NOT NULL,
    bio            TEXT,
    birth_year     YEAR,
    contact_email  VARCHAR(255)  NOT NULL UNIQUE,
    phone          VARCHAR(30),
    city           VARCHAR(100),
    website        VARCHAR(255),
    social_media   VARCHAR(255),
    is_active      BOOLEAN       NOT NULL DEFAULT TRUE,
    created_at     TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================
-- 3. ARTIST_DISCIPLINE  (N-N : artist ↔ discipline)
-- ============================================================
CREATE TABLE artist_discipline (
    artist_id      INT UNSIGNED NOT NULL,
    discipline_id  INT UNSIGNED NOT NULL,
    PRIMARY KEY (artist_id, discipline_id),
    CONSTRAINT fk_ad_artist     FOREIGN KEY (artist_id)     REFERENCES artist(id)     ON DELETE CASCADE,
    CONSTRAINT fk_ad_discipline FOREIGN KEY (discipline_id) REFERENCES discipline(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 4. ARTWORK
-- ============================================================
CREATE TABLE artwork (
    id             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    title          VARCHAR(255)  NOT NULL,
    creation_year  YEAR,
    type           VARCHAR(100),
    medium         VARCHAR(100),
    dimensions     VARCHAR(100),
    description    TEXT,
    price          DECIMAL(10,2) DEFAULT 0.00,
    status         ENUM('FOR_SALE','SOLD','EXHIBITED') NOT NULL DEFAULT 'FOR_SALE',
    artist_id      INT UNSIGNED  NOT NULL,
    created_at     TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_artwork_artist FOREIGN KEY (artist_id) REFERENCES artist(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================
-- 5. ARTWORK_TAG
-- ============================================================
CREATE TABLE artwork_tag (
    id    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name  VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- ============================================================
-- 6. ARTWORK_TAG_MAP  (N-N : artwork ↔ artwork_tag)
-- ============================================================
CREATE TABLE artwork_tag_map (
    artwork_id  INT UNSIGNED NOT NULL,
    tag_id      INT UNSIGNED NOT NULL,
    PRIMARY KEY (artwork_id, tag_id),
    CONSTRAINT fk_atm_artwork FOREIGN KEY (artwork_id) REFERENCES artwork(id)     ON DELETE CASCADE,
    CONSTRAINT fk_atm_tag     FOREIGN KEY (tag_id)     REFERENCES artwork_tag(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 7. GALLERY
-- ============================================================
CREATE TABLE gallery (
    id             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(200) NOT NULL,
    address        VARCHAR(300),
    owner_name     VARCHAR(150),
    opening_hours  VARCHAR(200),
    contact_phone  VARCHAR(30),
    rating         DECIMAL(3,2) DEFAULT 0.00 CHECK (rating BETWEEN 0 AND 5),
    website        VARCHAR(255),
    created_at     TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================
-- 8. EXHIBITION
-- ============================================================
CREATE TABLE exhibition (
    id             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    title          VARCHAR(255) NOT NULL,
    start_date     DATE         NOT NULL,
    end_date       DATE         NOT NULL,
    description    TEXT,
    curator_name   VARCHAR(150),
    theme          VARCHAR(150),
    gallery_id     INT UNSIGNED NOT NULL,
    created_at     TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_exh_gallery   FOREIGN KEY (gallery_id) REFERENCES gallery(id) ON DELETE RESTRICT,
    CONSTRAINT chk_exh_dates    CHECK (end_date > start_date)
) ENGINE=InnoDB;

-- ============================================================
-- 9. EXHIBITION_ARTWORK  (N-N : exhibition ↔ artwork)
-- ============================================================
CREATE TABLE exhibition_artwork (
    exhibition_id  INT UNSIGNED NOT NULL,
    artwork_id     INT UNSIGNED NOT NULL,
    added_at       TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (exhibition_id, artwork_id),
    CONSTRAINT fk_ea_exhibition FOREIGN KEY (exhibition_id) REFERENCES exhibition(id) ON DELETE CASCADE,
    CONSTRAINT fk_ea_artwork    FOREIGN KEY (artwork_id)    REFERENCES artwork(id)    ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 10. COMMUNITY_MEMBER
-- ============================================================
CREATE TABLE community_member (
    id               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name             VARCHAR(150) NOT NULL,
    email            VARCHAR(255) NOT NULL UNIQUE,
    birth_year       YEAR,
    phone            VARCHAR(30),
    city             VARCHAR(100),
    membership_type  ENUM('free','premium') NOT NULL DEFAULT 'free',
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================
-- 11. MEMBER_DISCIPLINE  (N-N : community_member ↔ discipline)
-- ============================================================
CREATE TABLE member_discipline (
    member_id      INT UNSIGNED NOT NULL,
    discipline_id  INT UNSIGNED NOT NULL,
    PRIMARY KEY (member_id, discipline_id),
    CONSTRAINT fk_md_member     FOREIGN KEY (member_id)     REFERENCES community_member(id) ON DELETE CASCADE,
    CONSTRAINT fk_md_discipline FOREIGN KEY (discipline_id) REFERENCES discipline(id)       ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 12. WORKSHOP
-- ============================================================
CREATE TABLE workshop (
    id                INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    title             VARCHAR(255)  NOT NULL,
    date              DATETIME      NOT NULL,
    duration_minutes  INT           DEFAULT 90,
    max_participants  INT           NOT NULL DEFAULT 10,
    price             DECIMAL(8,2)  DEFAULT 0.00,
    location          VARCHAR(255),
    description       TEXT,
    level             ENUM('beginner','intermediate','advanced') DEFAULT 'beginner',
    instructor_id     INT UNSIGNED  NOT NULL,
    created_at        TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_workshop_instructor FOREIGN KEY (instructor_id) REFERENCES artist(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================
-- 13. BOOKING
-- ============================================================
CREATE TABLE booking (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    workshop_id     INT UNSIGNED  NOT NULL,
    member_id       INT UNSIGNED  NOT NULL,
    booking_date    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_status  ENUM('PENDING','PAID','CANCELLED') NOT NULL DEFAULT 'PENDING',
    created_at      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_booking         UNIQUE (workshop_id, member_id),
    CONSTRAINT fk_booking_workshop FOREIGN KEY (workshop_id) REFERENCES workshop(id)         ON DELETE CASCADE,
    CONSTRAINT fk_booking_member   FOREIGN KEY (member_id)   REFERENCES community_member(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 14. REVIEW
-- ============================================================
CREATE TABLE review (
    id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    rating       TINYINT      NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment      TEXT,
    review_date  DATE         NOT NULL DEFAULT (CURRENT_DATE),
    reviewer_id  INT UNSIGNED NOT NULL,
    artwork_id   INT UNSIGNED NOT NULL,
    created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_review          UNIQUE (reviewer_id, artwork_id),
    CONSTRAINT fk_review_reviewer FOREIGN KEY (reviewer_id) REFERENCES community_member(id) ON DELETE CASCADE,
    CONSTRAINT fk_review_artwork  FOREIGN KEY (artwork_id)  REFERENCES artwork(id)          ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 15. TABLE D'AUDIT (pour les triggers étape 3)
-- ============================================================
CREATE TABLE event_audit (
    id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    table_name  VARCHAR(100) NOT NULL,
    operation   ENUM('INSERT','UPDATE','DELETE') NOT NULL,
    record_id   INT UNSIGNED,
    description TEXT,
    user_name   VARCHAR(100) DEFAULT (USER()),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

