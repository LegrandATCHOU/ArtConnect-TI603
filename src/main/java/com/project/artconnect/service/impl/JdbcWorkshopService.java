package com.project.artconnect.service.impl;

import com.project.artconnect.model.Booking;
import com.project.artconnect.model.CommunityMember;
import com.project.artconnect.model.Workshop;
import com.project.artconnect.persistence.JdbcWorkshopDao;
import com.project.artconnect.service.WorkshopService;
import com.project.artconnect.util.ConnectionManager;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Optional;

/**
 * Implémentation JDBC de WorkshopService.
 * La réservation (bookWorkshop) est gérée en transaction JDBC.
 * Le trigger trg_before_booking_insert côté BD vérifie la capacité maximale.
 */
public class JdbcWorkshopService implements WorkshopService {

    private final JdbcWorkshopDao workshopDao = new JdbcWorkshopDao();

    private static final String SQL_INSERT_BOOKING =
            "INSERT INTO booking (workshop_id, member_id, payment_status) " +
                    "VALUES (?, (SELECT id FROM community_member WHERE email = ?), 'PENDING')";

    private static final String SQL_FIND_BOOKINGS =
            "SELECT w.id, w.title, w.date, w.price, w.location, " +
                    "       b.payment_status, b.booking_date " +
                    "FROM booking b " +
                    "JOIN workshop w ON w.id = b.workshop_id " +
                    "JOIN community_member cm ON cm.id = b.member_id " +
                    "WHERE cm.email = ? " +
                    "ORDER BY b.booking_date DESC";

    @Override
    public List<Workshop> getAllWorkshops() {
        return workshopDao.findAll();
    }

    @Override
    public Optional<Workshop> getWorkshopByTitle(String title) {
        return workshopDao.findAll().stream()
                .filter(w -> w.getTitle().equalsIgnoreCase(title))
                .findFirst();
    }

    /**
     * Insère une réservation en base via une transaction JDBC.
     * Le trigger trg_before_booking_insert rejette automatiquement
     * si max_participants est atteint.
     */
    @Override
    public void bookWorkshop(Workshop workshop, CommunityMember member) {
        if (workshop == null || member == null) return;
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_INSERT_BOOKING)) {
            conn.setAutoCommit(false);
            try {
                ps.setLong(1, workshop.getId());
                ps.setString(2, member.getEmail());
                ps.executeUpdate();
                // Mise à jour locale de l'objet Java (cohérence mémoire)
                Booking b = new Booking(workshop, member);
                member.addBooking(b);
                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                throw new RuntimeException("Réservation impossible : " + e.getMessage(), e);
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur connexion bookWorkshop : " + e.getMessage(), e);
        }
    }

    @Override
    public List<Booking> getBookingsByMember(CommunityMember member) {
        if (member == null) return Collections.emptyList();
        List<Booking> bookings = new ArrayList<>();
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BOOKINGS)) {
            ps.setString(1, member.getEmail());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Workshop w = new Workshop();
                    w.setId(rs.getLong("id"));
                    w.setTitle(rs.getString("title"));
                    if (rs.getTimestamp("date") != null)
                        w.setDate(rs.getTimestamp("date").toLocalDateTime());
                    w.setPrice(rs.getDouble("price"));
                    w.setLocation(rs.getString("location"));

                    Booking b = new Booking(w, member);
                    b.setPaymentStatus(rs.getString("payment_status"));
                    if (rs.getTimestamp("booking_date") != null)
                        b.setBookingDate(rs.getTimestamp("booking_date").toLocalDateTime());
                    bookings.add(b);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur getBookingsByMember : " + e.getMessage(), e);
        }
        return bookings;
    }
}