package com.project.artconnect.util;

import com.project.artconnect.service.*;
import com.project.artconnect.service.impl.*;

/**
 * ServiceProvider — version JDBC (Étape 4).
 *
 * Remplace les services InMemory par les implémentations JDBC.
 * Pour revenir aux services en mémoire (ex: tests sans BD),
 * il suffit de substituer les classes ci-dessous par les InMemoryXxxService.
 *
 * Architecture : les services JDBC s'appuient sur leurs DAO respectifs,
 * qui eux-mêmes utilisent ConnectionManager pour obtenir une connexion JDBC.
 */
public class ServiceProvider {

    // ── Services JDBC ──────────────────────────────────────────────────────
    private static final JdbcArtistService     artistService     = new JdbcArtistService();
    private static final JdbcArtworkService    artworkService    = new JdbcArtworkService();
    private static final JdbcGalleryService    galleryService    = new JdbcGalleryService();
    private static final JdbcWorkshopService   workshopService   = new JdbcWorkshopService();
    private static final JdbcCommunityService  communityService  = new JdbcCommunityService();

    // Pas besoin d'initData() : chaque service charge ses données depuis la BD

    public static ArtistService    getArtistService()    { return artistService; }
    public static ArtworkService   getArtworkService()   { return artworkService; }
    public static GalleryService   getGalleryService()   { return galleryService; }
    public static WorkshopService  getWorkshopService()  { return workshopService; }
    public static CommunityService getCommunityService() { return communityService; }
}