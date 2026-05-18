# ArtConnect Pro

Application JavaFX de mise en valeur de la scène artistique locale.  
Projet réalisé dans le cadre du cours **Bases de Données 2 (TI603)** — EFREI Paris INGE1.

---

## Description

ArtConnect permet de :
- Mettre en relation des artistes (peintres, musiciens, photographes…)
- Présenter leurs œuvres
- Organiser des événements (expositions, ateliers)
- Permettre à des membres de découvrir les artistes et s'inscrire aux ateliers

---

## Technologies utilisées

| Technologie | Usage |
|---|---|
| Java 17 | Langage principal |
| JavaFX 17 | Interface graphique |
| MySQL 8 / XAMPP | Base de données |
| JDBC | Couche de persistance |
| Maven | Gestion des dépendances |

---

## Architecture

```
src/main/java/com/project/artconnect/
├── config/        → DatabaseConfig (URL, USER, PASSWORD)
├── dao/           → Interfaces DAO
├── model/         → Entités Java (Artist, Artwork, Workshop…)
├── persistence/   → Implémentations JDBC (JdbcXxxDao)
├── service/       → Interfaces + implémentations (Jdbc/InMemory)
├── ui/            → Contrôleurs JavaFX
└── util/          → ConnectionManager, ServiceProvider

sql/
├── 01_create.sql        → Création de la base (14 tables)
├── 02_insert.sql        → Données d'exemple
├── 03_advanced.sql      → Vues, index, triggers, procédures
├── 04_transactions.sql  → Scénarios transactionnels
└── 05_disciplines.sql   → Attribution des disciplines
```

---

## Installation

### 1. Base de données
1. Démarrer XAMPP → lancer MySQL
2. Ouvrir phpMyAdmin
3. Exécuter les scripts SQL dans l'ordre :
   ```
   sql/01_create.sql
   sql/02_insert.sql
   sql/03_advanced.sql
   sql/05_disciplines.sql
   ```

### 2. Configuration
Ouvrir `src/main/java/com/project/artconnect/config/DatabaseConfig.java` et adapter :
```java
public static final String URL      = "jdbc:mysql://localhost:3306/artconnect?...";
public static final String USER     = "root";
public static final String PASSWORD = "";  // Vide avec XAMPP
```

### 3. Lancer l'application
Dans IntelliJ — panneau Maven :
```
Lifecycle → package
Plugins → javafx → javafx:run
```

---

## Fonctionnalités

- **Artists** — CRUD complet, recherche, filtre discipline, tri
- **Artworks** — Catalogue avec filtres et changement de statut
- **Workshops** — Réservation en transaction JDBC
- **Galleries** — Cartes avec expositions associées
- **Exhibitions** — Statut dynamique (En cours / À venir / Terminée)
- **Community** — Gestion des membres avec disciplines et réservations
- **Discover** — Statistiques globales depuis MySQL

---

## Cours

**TI603 — Bases de Données 2** | EFREI Paris | Niveau INGE1 | 2025-2026
