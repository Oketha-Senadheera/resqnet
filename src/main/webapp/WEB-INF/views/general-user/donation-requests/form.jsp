<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="layout" tagdir="/WEB-INF/tags/layouts" %>
<layout:general-user-dashboard pageTitle="ResQnet - Notify Grama Niladhari" activePage="notify-grama-niladhari">
  <jsp:attribute name="styles">
    <style>
      h1 { margin:0 0 1rem; }
      .form-section { background:#fff; border:1px solid var(--color-border); border-radius:var(--radius-lg); padding:1.75rem; margin-bottom:1.5rem; }
      .form-section h2 { margin:0 0 1.25rem; font-size:1.15rem; font-weight:600; }
      .form-group { margin-bottom:1.25rem; }
      .form-group label { display:block; font-size:0.85rem; font-weight:600; margin-bottom:0.5rem; color:#333; }
      .form-group input[type="text"],
      .form-group textarea,
      .form-group select { width:100%; padding:0.75rem; border:1px solid var(--color-border); border-radius:var(--radius-md); font-size:0.85rem; font-family:inherit; }
      .form-group textarea { min-height:100px; resize:vertical; }
      .items-section { background:#f9f9f9; padding:1rem; border-radius:var(--radius-md); margin-bottom:1rem; }
      .item-row { display:grid; grid-template-columns:2fr 1fr auto; gap:0.75rem; margin-bottom:0.75rem; align-items:end; }
      .btn-add-item { all:unset; cursor:pointer; background:#e3e3e3; padding:0.75rem 1.25rem; border-radius:var(--radius-md); font-size:0.85rem; font-weight:600; display:inline-flex; align-items:center; gap:0.5rem; margin-bottom:1rem; }
      .btn-add-item:hover { background:#d3d3d3; }
      .btn-remove { all:unset; cursor:pointer; color:#dc2626; font-size:0.85rem; font-weight:600; padding:0.75rem; }
      .btn-submit { all:unset; cursor:pointer; background:var(--color-accent); color:#000; font-weight:600; font-size:0.9rem; padding:0.9rem 2rem; border-radius:999px; text-align:center; display:inline-block; }
      .btn-submit:hover { background:var(--color-accent-hover); }
      .alert { padding:0.75rem 1rem; border-radius:var(--radius-md); margin-bottom:1rem; font-size:0.85rem; }
      .alert.error { background:#fef2f2; border:1px solid #fecaca; color:#991b1b; }
      .alert.success { background:#f0fdf4; border:1px solid #bbf7d0; color:#166534; }
      @media (max-width:768px){ .item-row { grid-template-columns:1fr; } }
    </style>
  </jsp:attribute>
  <jsp:attribute name="scripts">
    <script>
      document.addEventListener('DOMContentLoaded', () => {
        // Initialize lucide icons if available. No dynamic item UI for notification form.
        if (window.lucide) lucide.createIcons();
      });
    </script>
  </jsp:attribute>
  <jsp:body>
    <h1>Notify Grama Niladhari</h1>

    <c:if test="${param.error == 'required'}">
      <div class="alert error">Please fill in all required fields.</div>
    </c:if>
    <c:if test="${param.error == 'submit'}">
      <div class="alert error">Failed to send notification. Please try again.</div>
    </c:if>
    <c:if test="${param.success == 'sent'}">
      <div class="alert success">Notification sent successfully.</div>
    </c:if>

    <!-- Frontend-only notification form (no Java/SQL) -->
    <form action="#" method="post" class="notification-form" novalidate>
      <div class="form-section" role="region" aria-labelledby="notify-gn-title">
        <h2 id="notify-gn-title">Notification Details</h2>

        <div class="form-group">
          <label for="notifyLocation">Location / Address *</label>
          <input type="text" id="notifyLocation" name="location" class="form-control" placeholder="e.g., 123 Coastal Rd, Beachside" required />
        </div>

        <div class="form-group">
          <label for="notifyContact">Contact Number *</label>
          <input type="tel" id="notifyContact" name="contactNumber" class="form-control" placeholder="+94 7xx xxx xxx" pattern="[0-9+\-\s()]{6,20}" required />
        </div>

        <div class="form-group">
          <label for="notifySituation">Situation Description *</label>
          <textarea id="notifySituation" name="situationDescription" class="form-control" rows="4" placeholder="Flooded house, need food" required></textarea>
        </div>

        <button type="submit" class="btn-submit" aria-label="Notify Grama Niladhari" style="display:inline-flex;align-items:center;gap:0.5rem;">
          <i data-lucide="bell" style="width:16px;height:16px;"></i>
          Notify Grama Niladhari
        </button>
      </div>
    </form>
  </jsp:body>
</layout:general-user-dashboard>
