package com.project.artconnect.persistence;

import com.project.artconnect.dao.ArtworkDao;
import com.project.artconnect.model.Artist;
import com.project.artconnect.model.Artwork;
import com.project.artconnect.model.ArtworkTag;
import com.project.artconnect.util.ConnectionManager;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Implémentation JDBC de ArtworkDao.
 * La jointure avec la table artist est résolue via une sous-requête pour
 * reconstruire la référence Artist dans l'objet Artwork.
 */
public class JdbcArtworkDao implements ArtworkDao {

    private static final String SQL_FIND_ALL =
            "SELECT aw.id, aw.title, aw.creation_year, aw.type, aw.medium, " +
                    "       aw.dimensions, aw.description, aw.price, aw.status, " +
                    "       a.id AS artist_id, a.name AS artist_name, a.city AS artist_city, " +
                    "       a.contact_email AS artist_email " +
                    "FROM artwork aw " +
                    "JOIN artist a ON a.id = aw.artist_id " +
                    "ORDER BY aw.title";

    private static final String SQL_FIND_BY_ARTIST =
            "SELECT aw.id, aw.title, aw.creation_year, aw.type, aw.medium, " +
                    "       aw.dimensions, aw.description, aw.price, aw.status, " +
                    "       a.id AS artist_id, a.name AS artist_name, a.city AS artist_city, " +
                    "       a.contact_email AS artist_email " +
                    "FROM artwork aw " +
                    "JOIN artist a ON a.id = aw.artist_id " +
                    "WHERE a.name = ? ORDER BY aw.title";

    private static final String SQL_FIND_TAGS =
            "SELECT t.name FROM artwork_tag t " +
                    "JOIN artwork_tag_map atm ON atm.tag_id = t.id " +
                    "WHERE atm.artwork_id = ?";

    private static final String SQL_INSERT =
            "INSERT INTO artwork (title, creation_year, type, medium, dimensions, " +
                    "                     description, price, status, artist_id) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, " +
                    "        (SELECT id FROM artist WHERE name = ?))";

    private static final String SQL_UPDATE =
            "UPDATE artwork SET creation_year = ?, type = ?, medium = ?, " +
                    "                   dimensions = ?, description = ?, price = ?, status = ? " +
                    "WHERE title = ?";

    private static final String SQL_DELETE =
            "DELETE FROM artwork WHERE title = ?";

    // ─── MAPPAGE ─────────────────────────────────────────────────────────────
    private Artwork mapRow(ResultSet rs) throws SQLException {
        Artwork aw = new Artwork();
        aw.setId(rs.getInt("id"));
        aw.setTitle(rs.getString("title"));
        aw.setCreationYear(rs.getInt("creation_year"));
        aw.setType(rs.getString("type"));
        aw.setMedium(rs.getString("medium"));
        aw.setDimensions(rs.getString("dimensions"));
        aw.setDescription(rs.getString("description"));
        aw.setPrice(rs.getDouble("price"));

        String statusStr = rs.getString("status");
        if (statusStr != null) {
            aw.setStatus(Artwork.Status.valueOf(statusStr));
        }

        // Reconstruction légère de l'artiste (sans charger toutes ses œuvres)
        Artist artist = new Artist();
        artist.setId(rs.getInt("artist_id"));
        artist.setName(rs.getString("artist_name"));
        artist.setCity(rs.getString("artist_city"));
        artist.setContactEmail(rs.getString("artist_email"));
        aw.setArtist(artist);
        return aw;
    }

    private void loadTags(Connection conn, Artwork artwork) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(SQL_FIND_TAGS)) {
            ps.setInt(1, artwork.getId());
            try (ResultSet rs = ps.executeQuery()) {
                List<ArtworkTag> tags = new ArrayList<>();
                while (rs.next()) {
                    tags.add(new ArtworkTag(rs.getString("name")));
                }
                artwork.setTags(tags);
            }
        }
    }

    // ─── MÉTHODES PUBLIQUES ──────────────────────────────────────────────────

    @Override
    public List<Artwork> findAll() {
        List<Artwork> result = new ArrayList<>();
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Artwork aw = mapRow(rs);
                loadTags(conn, aw);
                result.add(aw);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur findAll artworks : " + e.getMessage(), e);
        }
        return result;
    }

    @Override
    public List<Artwork> findByArtistName(String artistName) {
        List<Artwork> result = new ArrayList<>();
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_ARTIST)) {
            ps.setString(1, artistName);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Artwork aw = mapRow(rs);
                    loadTags(conn, aw);
                    result.add(aw);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur findByArtistName : " + e.getMessage(), e);
        }
        return result;
    }

    @Override
    public void save(Artwork artwork) {
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_INSERT,
                     Statement.RETURN_GENERATED_KEYS)) {
            conn.setAutoCommit(false);
            try {
                ps.setString(1, artwork.getTitle());
                ps.setObject(2, artwork.getCreationYear());
                ps.setString(3, artwork.getType());
                ps.setString(4, artwork.getMedium());
                ps.setString(5, artwork.getDimensions());
                ps.setString(6, artwork.getDescription());
                ps.setDouble(7, artwork.getPrice());
                ps.setString(8, artwork.getStatus() != null
                        ? artwork.getStatus().name() : Artwork.Status.FOR_SALE.name());
                ps.setString(9, artwork.getArtist().getName());
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) artwork.setId(keys.getInt(1));
                }
                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur save artwork : " + e.getMessage(), e);
        }
    }

    @Override
    public void update(Artwork artwork) {
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_UPDATE)) {
            ps.setObject(1, artwork.getCreationYear());
            ps.setString(2, artwork.getType());
            ps.setString(3, artwork.getMedium());
            ps.setString(4, artwork.getDimensions());
            ps.setString(5, artwork.getDescription());
            ps.setDouble(6, artwork.getPrice());
            ps.setString(7, artwork.getStatus() != null
                    ? artwork.getStatus().name() : Artwork.Status.FOR_SALE.name());
            ps.setString(8, artwork.getTitle());
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erreur update artwork : " + e.getMessage(), e);
        }
    }

    @Override
    public void delete(String title) {
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_DELETE)) {
            ps.setString(1, title);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erreur delete artwork : " + e.getMessage(), e);
        }
    }
}