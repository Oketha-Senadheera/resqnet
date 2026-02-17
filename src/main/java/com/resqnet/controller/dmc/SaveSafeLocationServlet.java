package com.resqnet.controller.dmc;

import com.resqnet.model.Role;
import com.resqnet.model.SafeLocation;
import com.resqnet.model.User;
import com.resqnet.model.dao.SafeLocationDAO;
import com.resqnet.model.dao.SafeLocationDAOImpl;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.IOException;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@WebServlet("/dmc/safe-locations/save")
public class SaveSafeLocationServlet extends HttpServlet {

    private SafeLocationDAO dao = new SafeLocationDAOImpl();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("authUser") == null) {
            resp.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }
        User user = (User) session.getAttribute("authUser");
        if (user.getRole() != Role.DMC) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        // Read JSON Body
        StringBuilder sb = new StringBuilder();
        try (BufferedReader reader = req.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }
        }
        String json = sb.toString();

        // Simple parsing using Regex
        String name = extract(json, "\"name\"\\s*:\\s*\"([^\"]+)\"");
        String latStr = extract(json, "\"lat\"\\s*:\\s*([0-9.-]+)");
        String lngStr = extract(json, "\"lng\"\\s*:\\s*([0-9.-]+)");

        if (name == null || latStr == null || lngStr == null) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid JSON");
            return;
        }

        try {
            double lat = Double.parseDouble(latStr);
            double lng = Double.parseDouble(lngStr);

            SafeLocation loc = new SafeLocation(name, lat, lng);
            dao.create(loc);

            resp.setStatus(HttpServletResponse.SC_OK);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"status\":\"success\"}");
        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid coordinates");
        }
    }

    private String extract(String json, String regex) {
        Pattern p = Pattern.compile(regex);
        Matcher m = p.matcher(json);
        if (m.find()) {
            return m.group(1);
        }
        return null;
    }
}
