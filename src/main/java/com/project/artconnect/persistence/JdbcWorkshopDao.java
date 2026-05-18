package com.project.artconnect.persistence;

import com.project.artconnect.dao.WorkshopDao;
import com.project.artconnect.model.Artist;
import com.project.artconnect.model.Workshop;
import com.project.artconnect.util.ConnectionManager;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/**
 * Implémentation JDBC de WorkshopDao.
 * Charge l'artiste instructeur par jointure directe.
 */
public class JdbcWorkshopDao implements WorkshopDao {

    private static final String SQL_FIND_ALL =
            "SELECT w.id, w.title, w.date, w.duration_minutes, w.max_participants, " +
                    "       w.price, w.location, w.description, w.level, " +
                    "       a.id AS artist_id, a.name AS artist_name, a.city AS artist_city " +
                    "FROM workshop w " +
                    "JOIN artist a ON a.id = w.instructor_id " +
                    "ORDER BY w.date";

    private static final String SQL_FIND_BY_ID =
            "SELECT w.id, w.title, w.date, w.duration_minutes, w.max_participants, " +
                    "       w.price, w.location, w.description, w.level, " +
                    "       a.id AS artist_id, a.name AS artist_name, a.city AS artist_city " +
                    "FROM workshop w " +
                    "JOIN artist a ON a.id = w.instructor_id " +
                    "WHERE w.id = ?";

    private Workshop mapRow(ResultSet rs) throws SQLException {
        Workshop w = new Workshop();
        w.setId(rs.getLong("id"));
        w.setTitle(rs.getString("title"));

        Timestamp ts = rs.getTimestamp("date");
        if (ts != null) w.setDate(ts.toLocalDateTime());

        w.setDurationMinutes(rs.getInt("duration_minutes"));
        w.setMaxParticipants(rs.getInt("max_participants"));
        w.setPrice(rs.getDouble("price"));
        w.setLocation(rs.getString("location"));
        w.setDescription(rs.getString("description"));
        w.setLevel(rs.getString("level"));

        Artist instructor = new Artist();
        instructor.setId(rs.getInt("artist_id"));
        instructor.setName(rs.getString("artist_name"));
        instructor.setCity(rs.getString("artist_city"));
        w.setInstructor(instructor);
        return w;
    }

    @Override
    public List<Workshop> findAll() {
        List<Workshop> result = new ArrayList<>();
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) result.add(mapRow(rs));
        } catch (SQLException e) {
            throw new RuntimeException("Erreur findAll workshops : " + e.getMessage(), e);
        }
        return result;
    }

    @Override
    public Optional<Workshop> findById(Long id) {
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_ID)) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return Optional.of(mapRow(rs));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur findById workshop : " + e.getMessage(), e);
        }
        return Optional.empty();
    }
}