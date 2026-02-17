package com.resqnet.controller.dmc;

import com.resqnet.model.Role;
import com.resqnet.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

import com.resqnet.model.dao.SafeLocationDAO;
import com.resqnet.model.dao.SafeLocationDAOImpl;
import com.resqnet.model.SafeLocation;
import java.util.List;

@WebServlet("/dmc/safe-locations")
public class SafeLocationsPageServlet extends HttpServlet {

    private SafeLocationDAO dao = new SafeLocationDAOImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("authUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        User user = (User) session.getAttribute("authUser");
        if (user.getRole() != Role.DMC) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        List<SafeLocation> locations = dao.findAll();
        req.setAttribute("locations", locations);
        req.setAttribute("displayName", user.getUsername());
        req.setAttribute("googleMapsApiKey", com.resqnet.util.Env.get("GOOGLE_MAPS_API_KEY"));
        req.getRequestDispatcher("/WEB-INF/views/dmc/demo/safe-locations.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("authUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        User user = (User) session.getAttribute("authUser");
        if (user.getRole() != Role.DMC) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String action = req.getParameter("action");
        if ("delete".equals(action)) {
            try {
                int id = Integer.parseInt(req.getParameter("id"));
                dao.deleteLocationById(id);
            } catch (NumberFormatException e) {
                // Ignore or log bad ID
            }
        }
        resp.sendRedirect(req.getContextPath() + "/dmc/safe-locations");
    }
}
