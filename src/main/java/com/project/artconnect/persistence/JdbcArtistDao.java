package com.project.artconnect.persistence;

import com.project.artconnect.dao.ArtistDao;
import com.project.artconnect.model.Artist;
import com.project.artconnect.model.Discipline;
import com.project.artconnect.util.ConnectionManager;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Implémentation JDBC de ArtistDao.
 * Toutes les requêtes utilisent des PreparedStatement pour éviter les injections SQL.
 * Les ressources (Connection, Statement, ResultSet) sont fermées via try-with-resources.
 */
public class JdbcArtistDao implements ArtistDao {

    // ─── REQUÊTES SQL ────────────────────────────────────────────────────────
    private static final String SQL_FIND_ALL =
            "SELECT id, name, bio, birth_year, contact_email, phone, city, " +
                    "       website, social_media, is_active " +
                    "FROM artist ORDER BY name";

    private static final String SQL_FIND_BY_CITY =
            "SELECT id, name, bio, birth_year, contact_email, phone, city, " +
                    "       website, social_media, is_active " +
                    "FROM artist WHERE city = ? ORDER BY name";

    private static final String SQL_FIND_DISCIPLINES =
            "SELECT d.name FROM discipline d " +
                    "JOIN artist_discipline ad ON ad.discipline_id = d.id " +
                    "WHERE ad.artist_id = ?";

    private static final String SQL_INSERT =
            "INSERT INTO artist (name, bio, birth_year, contact_email, phone, city, " +
                    "                    website, social_media, is_active) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

    private static final String SQL_UPDATE =
            "UPDATE artist SET bio = ?, birth_year = ?, phone = ?, city = ?, " +
                    "                  website = ?, social_media = ?, is_active = ? " +
                    "WHERE name = ?";

    private static final String SQL_DELETE =
            "DELETE FROM artist WHERE name = ?";

    private static final String SQL_GET_ID =
            "SELECT id FROM artist WHERE name = ?";

    // ─── MAPPAGE ResultSet → Artist ──────────────────────────────────────────
    private Artist mapRow(ResultSet rs) throws SQLException {
        Artist a = new Artist();
        a.setId(rs.getInt("id"));
        a.setName(rs.getString("name"));
        a.setBio(rs.getString("bio"));
        a.setBirthYear(rs.getInt("birth_year"));
        a.setContactEmail(rs.getString("contact_email"));
        a.setPhone(rs.getString("phone"));
        a.setCity(rs.getString("city"));
        a.setWebsite(rs.getString("website"));
        a.setSocialMedia(rs.getString("social_media"));
        a.setActive(rs.getBoolean("is_active"));
        return a;
    }

    /** Charge les disciplines d'un artiste via la table artist_discipline. */
    private void loadDisciplines(Connection conn, Artist artist) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(SQL_FIND_DISCIPLINES)) {
            ps.setInt(1, artist.getId());
            try (ResultSet rs = ps.executeQuery()) {
                List<Discipline> disciplines = new ArrayList<>();
                while (rs.next()) {
                    disciplines.add(new Discipline(rs.getString("name")));
                }
                artist.setDisciplines(disciplines);
            }
        }
    }

    // ─── MÉTHODES PUBLIQUES ──────────────────────────────────────────────────

    @Override
    public List<Artist> findAll() {
        List<Artist> result = new ArrayList<>();
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Artist a = mapRow(rs);
                loadDisciplines(conn, a);
                result.add(a);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur findAll artists : " + e.getMessage(), e);
        }
        return result;
    }

    @Override
    public List<Artist> findByCity(String city) {
        List<Artist> result = new ArrayList<>();
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_CITY)) {
            ps.setString(1, city);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Artist a = mapRow(rs);
                    loadDisciplines(conn, a);
                    result.add(a);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur findByCity artists : " + e.getMessage(), e);
        }
        return result;
    }

    @Override
    public void save(Artist artist) {
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_INSERT,
                     Statement.RETURN_GENERATED_KEYS)) {
            conn.setAutoCommit(false);
            try {
                ps.setString(1, artist.getName());
                ps.setString(2, artist.getBio());
                ps.setObject(3, artist.getBirthYear());
                ps.setString(4, artist.getContactEmail());
                ps.setString(5, artist.getPhone());
                ps.setString(6, artist.getCity());
                ps.setString(7, artist.getWebsite());
                ps.setString(8, artist.getSocialMedia());
                ps.setBoolean(9, artist.isActive());
                ps.executeUpdate();

                // Récupérer l'id généré pour lier les disciplines
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        artist.setId(keys.getInt(1));
                    }
                }
                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur save artist : " + e.getMessage(), e);
        }
    }

    @Override
    public void update(Artist artist) {
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_UPDATE)) {
            ps.setString(1, artist.getBio());
            ps.setObject(2, artist.getBirthYear());
            ps.setString(3, artist.getPhone());
            ps.setString(4, artist.getCity());
            ps.setString(5, artist.getWebsite());
            ps.setString(6, artist.getSocialMedia());
            ps.setBoolean(7, artist.isActive());
            ps.setString(8, artist.getName());
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erreur update artist : " + e.getMessage(), e);
        }
    }

    @Override
    public void delete(String artistName) {
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_DELETE)) {
            ps.setString(1, artistName);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erreur delete artist : " + e.getMessage(), e);
        }
    }
}