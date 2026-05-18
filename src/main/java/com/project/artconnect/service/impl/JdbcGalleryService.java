package com.project.artconnect.service.impl;

import com.project.artconnect.model.Exhibition;
import com.project.artconnect.model.Gallery;
import com.project.artconnect.service.GalleryService;
import com.project.artconnect.util.ConnectionManager;

import java.sql.*;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Optional;

public class JdbcGalleryService implements GalleryService {

    private static final String SQL_FIND_ALL_GALLERIES =
        "SELECT id, name, address, owner_name, opening_hours, contact_phone, rating, website " +
        "FROM gallery ORDER BY name";

    private static final String SQL_FIND_EXHIBITIONS =
        "SELECT e.id, e.title, e.start_date, e.end_date, e.description, " +
        "       e.curator_name, e.theme " +
        "FROM exhibition e " +
        "WHERE e.gallery_id = ? ORDER BY e.start_date";

    private List<Gallery> findAllGalleries() {
        List<Gallery> result = new ArrayList<>();
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ALL_GALLERIES);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Gallery g = new Gallery();
                g.setId(rs.getInt("id"));
                g.setName(rs.getString("name"));
                g.setAddress(rs.getString("address"));
                g.setOwnerName(rs.getString("owner_name"));
                g.setOpeningHours(rs.getString("opening_hours"));
                g.setContactPhone(rs.getString("contact_phone"));
                g.setRating(rs.getDouble("rating"));
                g.setWebsite(rs.getString("website"));
                result.add(g);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur findAll galleries : " + e.getMessage(), e);
        }
        return result;
    }

    @Override
    public List<Gallery> getAllGalleries() {
        return findAllGalleries();
    }

    @Override
    public Optional<Gallery> getGalleryByName(String name) {
        return findAllGalleries().stream()
            .filter(g -> g.getName().equalsIgnoreCase(name))
            .findFirst();
    }

    @Override
    public List<Exhibition> getExhibitionsByGallery(Gallery gallery) {
        if (gallery == null) return Collections.emptyList();
        List<Exhibition> result = new ArrayList<>();
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_EXHIBITIONS)) {
            ps.setInt(1, gallery.getId());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Exhibition e = new Exhibition();
                    e.setTitle(rs.getString("title"));
                    if (rs.getDate("start_date") != null)
                        e.setStartDate(rs.getDate("start_date").toLocalDate());
                    if (rs.getDate("end_date") != null)
                        e.setEndDate(rs.getDate("end_date").toLocalDate());
                    e.setDescription(rs.getString("description"));
                    e.setCuratorName(rs.getString("curator_name"));
                    e.setTheme(rs.getString("theme"));
                    e.setGallery(gallery);
                    result.add(e);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur getExhibitionsByGallery : " + e.getMessage(), e);
        }
        return result;
    }
}
