package com.resqnet.model.dao;

import com.resqnet.model.SafeLocation;
import com.resqnet.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SafeLocationDAOImpl implements SafeLocationDAO {

    @Override
    public List<SafeLocation> findAll() {
        List<SafeLocation> list = new ArrayList<>();
        String sql = "SELECT location_id, location_name, latitude, longitude, created_at FROM safe_locations ORDER BY created_at DESC";
        try (Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(map(rs));
            }
        } catch (SQLException e) {
            throw new RuntimeException("Error fetching safe locations", e);
        }
        return list;
    }

    @Override
    public int create(SafeLocation loc) {
        String sql = "INSERT INTO safe_locations(location_name, latitude, longitude) VALUES(?,?,?)";
        try (Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, loc.getName());
            ps.setDouble(2, loc.getLatitude());
            ps.setDouble(3, loc.getLongitude());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int id = keys.getInt(1);
                    loc.setId(id);
                    return id;
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Error creating safe location", e);
        }
        return 0;
    }

    @Override
    public void deleteLocationById(int id) {
        String sql = "DELETE FROM safe_locations WHERE location_id = ?";
        try (Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Error deleting safe location with ID: " + id, e);
        }
    }

    private SafeLocation map(ResultSet rs) throws SQLException {
        return new SafeLocation(
                rs.getInt("location_id"),
                rs.getString("location_name"),
                rs.getDouble("latitude"),
                rs.getDouble("longitude"),
                rs.getTimestamp("created_at"));
    }
}
