package com.project.artconnect.persistence;

import com.project.artconnect.dao.CommunityMemberDao;
import com.project.artconnect.model.CommunityMember;
import com.project.artconnect.model.Discipline;
import com.project.artconnect.util.ConnectionManager;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/**
 * Implémentation JDBC de CommunityMemberDao.
 */
public class JdbcCommunityMemberDao implements CommunityMemberDao {

    private static final String SQL_FIND_ALL =
            "SELECT id, name, email, birth_year, phone, city, membership_type " +
                    "FROM community_member ORDER BY name";

    private static final String SQL_FIND_BY_ID =
            "SELECT id, name, email, birth_year, phone, city, membership_type " +
                    "FROM community_member WHERE id = ?";

    private static final String SQL_FIND_DISCIPLINES =
            "SELECT d.name FROM discipline d " +
                    "JOIN member_discipline md ON md.discipline_id = d.id " +
                    "WHERE md.member_id = ?";

    private CommunityMember mapRow(ResultSet rs) throws SQLException {
        CommunityMember m = new CommunityMember();
        m.setId(rs.getLong("id"));
        m.setName(rs.getString("name"));
        m.setEmail(rs.getString("email"));
        m.setBirthYear(rs.getInt("birth_year"));
        m.setPhone(rs.getString("phone"));
        m.setCity(rs.getString("city"));
        m.setMembershipType(rs.getString("membership_type"));
        return m;
    }

    private void loadDisciplines(Connection conn, CommunityMember member) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(SQL_FIND_DISCIPLINES)) {
            ps.setLong(1, member.getId());
            try (ResultSet rs = ps.executeQuery()) {
                List<Discipline> disciplines = new ArrayList<>();
                while (rs.next()) disciplines.add(new Discipline(rs.getString("name")));
                member.setFavoriteDisciplines(disciplines);
            }
        }
    }

    @Override
    public List<CommunityMember> findAll() {
        List<CommunityMember> result = new ArrayList<>();
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_ALL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                CommunityMember m = mapRow(rs);
                loadDisciplines(conn, m);
                result.add(m);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur findAll members : " + e.getMessage(), e);
        }
        return result;
    }

    @Override
    public Optional<CommunityMember> findById(Long id) {
        try (Connection conn = ConnectionManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(SQL_FIND_BY_ID)) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    CommunityMember m = mapRow(rs);
                    loadDisciplines(conn, m);
                    return Optional.of(m);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erreur findById member : " + e.getMessage(), e);
        }
        return Optional.empty();
    }
}