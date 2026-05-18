package com.project.artconnect.service.impl;

import com.project.artconnect.model.CommunityMember;
import com.project.artconnect.model.Review;
import com.project.artconnect.persistence.JdbcCommunityMemberDao;
import com.project.artconnect.service.CommunityService;
import com.project.artconnect.util.ConnectionManager;

import java.sql.*;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Optional;

public class JdbcCommunityService implements CommunityService {

    private final JdbcCommunityMemberDao memberDao = new JdbcCommunityMemberDao();

    private static final String SQL_FIND_REVIEWS =
        "SELECT r.rating, r.comment, r.review_date, " +
        "       aw.title AS artwork_title " +
        "FROM review r " +
        "JOIN artwork aw ON aw.id = r.artwork_id " +
        "WHERE r.reviewer_id = ? ORDER BY r.review_date DESC";

    @Override
    public List<CommunityMember> getAllMembers() {
        return memberDao.findAll();
    }

    @Override
    public Optional<CommunityMember> getMemberByName(String name) {
        return memberDao.findAll().stream()
            .filter(m -> m.getName().equalsIgnoreCase(name))
            .findFirst();
    }

    @Override
    public List<Review> getReviewsByMember(CommunityMember member) {
        if (member == null) return Collections.emptyList();
        List<Review> result = new ArrayList<>();
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_REVIEWS)) {
            ps.setLong(1, member.getId());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setRating(rs.getInt("rating"));
                    r.setComment(rs.getString("comment"));
                    if (rs.getDate("review_date") != null)
                        r.setReviewDate(rs.getDate("review_date").toLocalDate());
                    r.setReviewer(member);
                    result.add(r);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur getReviewsByMember : " + e.getMessage(), e);
        }
        return result;
    }
}
