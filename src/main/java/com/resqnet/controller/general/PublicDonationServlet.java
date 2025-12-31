package com.resqnet.controller.general;

// Correct DAO Imports
import com.resqnet.model.dao.CollectionPointDAO;
import com.resqnet.model.dao.DonationDAO;
import com.resqnet.model.dao.DonationItemDAO;
import com.resqnet.model.dao.DonationItemsCatalogDAO;

// Correct Model Imports
import com.resqnet.model.Donation;
import com.resqnet.model.DonationItem;

// Correct Jakarta Imports (Tomcat 10+)
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Date;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/anonymous/donate")
public class PublicDonationServlet extends HttpServlet {

    private CollectionPointDAO collectionPointDAO;
    private DonationItemsCatalogDAO donationItemsCatalogDAO;
    private DonationDAO donationDAO;
    private DonationItemDAO donationItemDAO;

    @Override
    public void init() {
        collectionPointDAO = new CollectionPointDAO();
        donationItemsCatalogDAO = new DonationItemsCatalogDAO();
        donationDAO = new DonationDAO();
        donationItemDAO = new DonationItemDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. Get List of Collection Points (using findAll)
        request.setAttribute("collectionPoints", collectionPointDAO.findAll());

        // 2. Get List of Items for the menu (using findAll)
        request.setAttribute("itemsCatalog", donationItemsCatalogDAO.findAll());

        // 3. Forward to the Form JSP
        request.getRequestDispatcher("/WEB-INF/views/public/make-donation/form.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();

        try {
            // 1. Capture Form Data
            String name = request.getParameter("donorName");
            String contact = request.getParameter("donorContact");
            String email = request.getParameter("donorEmail");
            String address = request.getParameter("donorAddress");
            int collectionPointId = Integer.parseInt(request.getParameter("collectionPoint"));
            Date collectionDate = Date.valueOf(request.getParameter("collectionDate"));
            String timeSlot = request.getParameter("timeSlot");
            String notes = request.getParameter("specialNotes");

            // 2. Create and Populate Donation Object (Using YOUR Model fields)
            Donation donation = new Donation();
            donation.setUserId(0); // 0 = Anonymous
            donation.setCollectionPointId(collectionPointId);
            donation.setName(name);           // Correct setter from your file
            donation.setContactNumber(contact); // Correct setter from your file
            donation.setEmail(email);         // Correct setter from your file
            donation.setAddress(address);     // Correct setter from your file
            donation.setCollectionDate(collectionDate);
            donation.setTimeSlot(timeSlot);
            donation.setSpecialNotes(notes);
            donation.setConfirmation(true);
            donation.setStatus("Pending");

            // 3. Save Donation & Get the New ID
            int newDonationId = donationDAO.create(donation);

            // 4. Handle Selected Items
            String[] itemIds = request.getParameterValues("itemId");
            String[] quantities = request.getParameterValues("quantity");

            if (itemIds != null) {
                for (int i = 0; i < itemIds.length; i++) {
                    DonationItem item = new DonationItem();
                    item.setDonationId(newDonationId); // Link item to the main donation
                    item.setItemId(Integer.parseInt(itemIds[i]));
                    item.setQuantity(Integer.parseInt(quantities[i]));

                    // Save individual item
                    donationItemDAO.create(item);
                }
            }

            // 5. Success Message & Redirect
            session.setAttribute("successMessage", "Thank you! Your donation request has been submitted successfully.");
            response.sendRedirect(request.getContextPath() + "/anonymous/donate");

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorMessage", "Error submitting donation: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/anonymous/donate");
        }
    }
}