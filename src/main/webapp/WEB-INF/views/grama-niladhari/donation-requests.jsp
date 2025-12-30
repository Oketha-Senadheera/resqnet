<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="layout" tagdir="/WEB-INF/tags/layouts" %>
<layout:grama-niladhari-dashboard pageTitle="ResQnet - Donation Requests (GN)" activePage="donation-requests">
  <jsp:attribute name="styles">
    <style>
      h1 { margin:0 0 0.5rem; }
      .subtitle { color:#9a8b5a; font-size:0.75rem; margin-bottom:1.2rem; }
      .tabs { display:flex; gap:2.75rem; border-bottom:1px solid var(--color-border); margin-bottom:1rem; position:relative; }
      .tab-btn { all:unset; cursor:pointer; font-size:0.85rem; font-weight:600; padding:0.9rem 0; color:#222; transition:color 0.2s; }
      .tab-btn.active { color:#000; }
      .tab-btn:hover { color:#000; }
      .tab-indicator { position:absolute; bottom:-1px; height:2px; background:var(--color-accent); transition:transform .25s ease, width .25s ease; }
      .tab-panel { display:none; }
      .tab-panel.active { display:block; }
      .table-shell { border:1px solid var(--color-border); border-radius:var(--radius-lg); overflow:hidden; background:#fff; }
      table { width:100%; border-collapse:collapse; font-size:0.8rem; }
      table thead th { text-align:left; padding:0.85rem 1rem; background:#fafafa; font-weight:600; font-size:0.75rem; color:#555; border-bottom:1px solid var(--color-border); }
      table tbody td { padding:1rem; border-bottom:1px solid var(--color-border); vertical-align:top; }
      table tbody tr:last-child td { border-bottom:none; }
      table tbody tr:hover { background:#f9f9f9; }
      .action-pills { display:flex; gap:0.55rem; align-items:center; flex-wrap:wrap; }
      .pill { all:unset; cursor:pointer; font-size:0.7rem; font-weight:600; padding:0.5rem 1rem; border-radius:999px; background:#e3e3e3; display:inline-flex; align-items:center; gap:0.35rem; transition:background 0.2s; }
      .pill:hover { background:#d3d3d3; }
      .pill svg { width:14px; height:14px; }
      .pill.verify { background:#d1fae5; color:#065f46; }
      .pill.verify:hover { background:#a7f3d0; }
      .status-badge { display:inline-block; padding:0.3rem 0.75rem; border-radius:999px; font-size:0.7rem; font-weight:600; }
      .status-pending { background:#fef3c7; color:#92400e; }
      .status-approved { background:#d1fae5; color:#065f46; }
      .items-list { font-size:0.75rem; line-height:1.6; }
      .alert { padding:0.75rem 1rem; border-radius:var(--radius-md); margin-bottom:1rem; font-size:0.85rem; }
      .alert.success { background:#f0fdf4; border:1px solid #bbf7d0; color:#166534; }
      .alert.error { background:#fef2f2; border:1px solid #fecaca; color:#991b1b; }
      .empty-state { text-align:center; padding:3rem 1rem; color:#666; }

      /* Custom modal styles (no Bootstrap) */
      #donationModal { display: none; position: fixed; z-index: 1000; top: 0; left: 0; right: 0; bottom: 0; background: rgba(0,0,0,0.5); }
      #donationModal .modal-dialog { display: block; height: 100%; }
      #donationModal .modal-content { margin: 10% auto; width: 50%; background: #fff; padding: 20px; border-radius: 6px; box-shadow: 0 8px 24px rgba(0,0,0,0.2); position: relative; }
      #donationModal .modal-header { display:flex; align-items:center; justify-content:space-between; }
      #donationModal .modal-body { margin-top: 10px; }
      #donationModal .modal-footer { display:flex; gap:0.5rem; justify-content:flex-end; margin-top: 1rem; }
      #donationModal .btn-close { background:transparent; border:none; font-size:1.25rem; cursor:pointer; }

      @media (max-width:780px){
        table thead { display:none; }
        table tbody td { display:block; padding:0.6rem 1rem; }
        table tbody tr { border-bottom:1px solid var(--color-border); }
        table tbody td::before { content:attr(data-label); display:block; font-weight:600; margin-bottom:0.25rem; }
        #donationModal .modal-content { width: 90%; margin: 5% auto; }
      }
    </style>
  </jsp:attribute>
  <jsp:attribute name="scripts">
    <script>
      document.addEventListener('DOMContentLoaded', () => {
        if(window.lucide) lucide.createIcons();
        
        const tabs = document.querySelectorAll('.tab-btn');
        const panels = document.querySelectorAll('.tab-panel');
        const indicator = document.querySelector('.tab-indicator');
        
        function positionIndicator(btn) {
          indicator.style.width = btn.offsetWidth + 'px';
          indicator.style.transform = 'translateX(' + btn.offsetLeft + 'px)';
        }
        
        tabs.forEach((tab, idx) => {
          tab.addEventListener('click', () => {
            tabs.forEach(t => t.classList.remove('active'));
            panels.forEach(p => p.classList.remove('active'));
            
            tab.classList.add('active');
            panels[idx].classList.add('active');
            positionIndicator(tab);
          });
        });
        
        // Initialize
        const activeTab = document.querySelector('.tab-btn.active');
        if (activeTab) positionIndicator(activeTab);
        
        window.addEventListener('resize', () => {
          const activeTab = document.querySelector('.tab-btn.active');
          if (activeTab) positionIndicator(activeTab);
        });
      });
      
      function verifyRequest(requestId) {
        if (confirm('Are you sure you want to verify and approve this donation request?')) {
          const form = document.createElement('form');
          form.method = 'POST';
          form.action = '${pageContext.request.contextPath}/gn/donation-requests/verify';
          
          const input = document.createElement('input');
          input.type = 'hidden';
          input.name = 'requestId';
          input.value = requestId;
          
          form.appendChild(input);
          document.body.appendChild(form);
          form.submit();
        }
      }

      // ---- Modal open/close and calculation logic (plain JS) ----
      (function(){
        const modal = document.getElementById('donationModal');
        if (!modal) return;

        function openModal() { modal.style.display = 'block'; }
        function closeModal() { modal.style.display = 'none'; }

        // Open modal when any Request Donation button is clicked
        document.querySelectorAll('button[data-request-id]').forEach(btn => {
          const label = (btn.getAttribute('aria-label') || '').toLowerCase();
          if (label.includes('request donation')) {
            btn.addEventListener('click', () => {
                // optional: store request id in a hidden input if needed later
                const reqId = btn.getAttribute('data-request-id');
                let hidden = document.getElementById('donationRequestIdInput');
                if (!hidden) {
                  hidden = document.createElement('input'); hidden.type = 'hidden'; hidden.id = 'donationRequestIdInput'; document.getElementById('donationRequestForm')?.appendChild(hidden);
                }
                hidden.value = reqId || '';
                openModal();
              });
          }
        });

        // Close modal on clicking close buttons
        modal.querySelectorAll('[data-bs-dismiss], .btn-close').forEach(el => el.addEventListener('click', closeModal));

        // Close when clicking backdrop
        modal.addEventListener('click', (e) => { if (e.target === modal) closeModal(); });

        // Calculation logic
        const calculateBtn = document.getElementById('calculateBtn');
        const resultsDiv = document.getElementById('calculationResults');
        const categorySelect = document.getElementById('packageCategorySelect');
        const headCountInput = document.getElementById('headCountInput');
        const daysInput = document.getElementById('daysInput');
        const submitRequestBtn = document.getElementById('submitRequestBtn');

        if (!calculateBtn) return;

        const categories = {
          pregnant: {
            daily: { Water:3, Rice:400, Biscuits:250, Protein:150, Milk:50 },
            oneTime: { Blanket:1, 'Hygiene Kit':1 }
          },
          elderly: {
            daily: { Water:2.5, 'Soft Food':350, Biscuits:200, Meds:1 },
            oneTime: { Blanket:1, 'Hygiene Kit':1 }
          },
          children: {
            daily: { Water:2, Rice:350, Biscuits:150, Milk:30 },
            oneTime: { Blanket:1, 'Hygiene Kit':1 }
          },
          toddlers: {
            daily: { Water:1.2, Cereal:200, 'Milk Formula':60, Diapers:5 },
            oneTime: { 'Baby Blanket':1 }
          },
          adults: {
            daily: { Water:2.5, Rice:400, Biscuits:200, Soap:1/3 },
            oneTime: { Blanket:1 }
          }
        };

        const units = {
          Water: 'L', Rice: 'g', Biscuits: 'g', Protein: 'g', Milk: 'g', 'Soft Food': 'g', Cereal: 'g', 'Milk Formula': 'g', Diapers: 'pcs', Meds: 'doses', Soap: 'bars', Blanket: 'pcs', 'Hygiene Kit': 'pcs', 'Baby Blanket': 'pcs'
        };

        calculateBtn.addEventListener('click', () => {
          const cat = (categorySelect?.value) || 'adults';
          const people = parseInt(headCountInput?.value || '0', 10);
          const days = parseInt(daysInput?.value || '0', 10);

          if (!people || people <= 0 || !days || days <= 0) {
            resultsDiv.innerHTML = '<div class="alert error">Please enter a valid head count and duration (days).</div>';
            return;
          }

          const spec = categories[cat];
          if (!spec) {
            resultsDiv.innerHTML = '<div class="alert error">Unknown package category selected.</div>';
            return;
          }

          const daily = spec.daily || {};
          const oneTime = spec.oneTime || {};

          let html = '<ul>';

          // Daily items: qtyPer * people * days
          Object.keys(daily).forEach(key => {
            const qtyPer = daily[key];
            const total = qtyPer * people * days;
            const unit = units[key] || '';
            let formatted;

            if (unit === 'L') {
              formatted = total.toFixed(1) + ' L';
            } else if (unit === 'g') {
              formatted = Math.round(total) + ' g';
            } else if (unit === 'pcs' || unit === 'doses') {
              formatted = Math.ceil(total) + ' ' + unit;
            } else if (unit === 'bars') {
              formatted = Math.ceil(total) + ' bars';
            } else {
              formatted = total + ' ' + unit;
            }

            html += '<li>' + key + ': ' + formatted + '</li>';
          });

          // One-time items: qty * people
          Object.keys(oneTime).forEach(key => {
            const qty = oneTime[key] * people;
            html += '<li>' + key + ': ' + qty + ' pcs</li>';
          });

          html += '</ul>';
          resultsDiv.innerHTML = html;

          // Show the submit button after calculation
          submitRequestBtn.style.display = 'inline-block';
        });

        // Submit request button click handler
        submitRequestBtn.addEventListener('click', () => {
          const cat = (categorySelect?.value) || 'adults';
          const people = parseInt(headCountInput?.value || '0', 10);

          alert('Request ID: ' + document.getElementById('donationRequestIdInput').value + '\nCategory: ' + cat + '\nHead Count: ' + people);
        });

      })();

    </script>
  </jsp:attribute>
  <jsp:body>
    <h1>Donation Requests</h1>
    <div class="subtitle">Manage donation requests in your division</div>
    
    <c:if test="${param.success == 'verified'}">
      <div class="alert success">Donation request verified and approved successfully!</div>
    </c:if>
    <c:if test="${param.success == 'updated'}">
      <div class="alert success">Donation request updated successfully!</div>
    </c:if>
    <c:if test="${param.error != null}">
      <div class="alert error">An error occurred. Please try again.</div>
    </c:if>
    
    <div class="tabs" role="tablist">
      <button class="tab-btn active" role="tab">Pending Donation Requests</button>
      <button class="tab-btn" role="tab">Approved Donation Requests</button>
      <span class="tab-indicator" aria-hidden="true"></span>
    </div>
    
    <div class="tab-panel active">
      <c:choose>
        <c:when test="${not empty pendingRequests}">
          <div class="table-shell">
            <table>
              <thead>
                <tr>
                  <th>Request ID</th>
                  <th>Submitted By</th>
                  <th>Relief Center</th>
                  <th>Contact Number</th>
                  <th>Situation / Description</th>
                  <th>Submitted Date</th>
                  <th>Actions</th>
                </tr>
              </thead>
              <tbody>
                <!-- Dummy rows for visual/layout preview -->
                <tr>
                  <td data-label="Request ID">RQ-001</td>
                  <td data-label="Submitted By">John Doe<br/><small>GN Area A</small></td>
                  <td data-label="Relief Center">Beachside Relief Center</td>
                  <td data-label="Contact Number">0771234567</td>
                  <td data-label="Situation / Description">Flooded house, needs food</td>
                  <td data-label="Submitted Date">2025-11-15 10:23</td>
                  <td data-label="Actions">
                    <div class="action-pills">
                      <button class="pill verify" onclick="verifyRequest('RQ-001')" aria-label="Verify request RQ-001">
                        <i data-lucide="check"></i>
                        <span>Verify</span>
                      </button>
                      <button type="button" class="pill" aria-label="Request donation for RQ-001" data-request-id="RQ-001" data-bs-toggle="modal" data-bs-target="#donationModal" style="background:#2563eb;color:#fff;">
                        <i data-lucide="gift"></i>
                        <span>Request Donation</span>
                      </button>
                    </div>
                  </td>
                </tr>

                <tr>
                  <td data-label="Request ID">RQ-002</td>
                  <td data-label="Submitted By">Mary Fernando<br/><small>GN Area B</small></td>
                  <td data-label="Relief Center">Riverbank Relief Center</td>
                  <td data-label="Contact Number">0779876543</td>
                  <td data-label="Situation / Description">Collapsed roof, needs shelter materials</td>
                  <td data-label="Submitted Date">2025-11-16 14:05</td>
                  <td data-label="Actions">
                    <div class="action-pills">
                      <button class="pill verify" onclick="verifyRequest('RQ-002')" aria-label="Verify request RQ-002">
                        <i data-lucide="check"></i>
                        <span>Verify</span>
                      </button>
                      <button type="button" class="pill" aria-label="Request donation for RQ-002" data-request-id="RQ-002" data-bs-toggle="modal" data-bs-target="#donationModal" style="background:#2563eb;color:#fff;">
                        <i data-lucide="gift"></i>
                        <span>Request Donation</span>
                      </button>
                    </div>
                  </td>
                </tr>

                <tr>
                  <td data-label="Request ID">RQ-003</td>
                  <td data-label="Submitted By">Kumar Perera<br/><small>GN Area C</small></td>
                  <td data-label="Relief Center">Hillside Relief Center</td>
                  <td data-label="Contact Number">0775551212</td>
                  <td data-label="Situation / Description">Stranded family, requires medical aid</td>
                  <td data-label="Submitted Date">2025-11-18 09:47</td>
                  <td data-label="Actions">
                    <div class="action-pills">
                      <button class="pill verify" onclick="verifyRequest('RQ-003')" aria-label="Verify request RQ-003">
                        <i data-lucide="check"></i>
                        <span>Verify</span>
                      </button>
                      <button type="button" class="pill" aria-label="Request donation for RQ-003" data-request-id="RQ-003" data-bs-toggle="modal" data-bs-target="#donationModal" style="background:#2563eb;color:#fff;">
                        <i data-lucide="gift"></i>
                        <span>Request Donation</span>
                      </button>
                    </div>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </c:when>
        <c:otherwise>
          <div class="empty-state">
            <i data-lucide="inbox" style="width:48px;height:48px;margin-bottom:1rem;"></i>
            <p>No pending donation requests.</p>
          </div>
        </c:otherwise>
      </c:choose>
    </div>
    
    <div class="tab-panel">
      <c:choose>
        <c:when test="${not empty approvedRequests}">
          <div class="table-shell">
            <table>
              <thead>
                <tr>
                  <th>Request ID</th>
                  <th>Submitted By</th>
                  <th>Relief Center</th>
                  <th>Requested Items</th>
                  <th>Notes</th>
                  <th>Submitted Date</th>
                  <th>Approved Date</th>
                </tr>
              </thead>
              <tbody>
                <c:forEach var="request" items="${approvedRequests}">
                  <tr>
                    <td data-label="Request ID">#${request.requestId}</td>
                    <td data-label="Submitted By">
                      ${request.userName}<br/>
                      <small>${request.userContact != null ? request.userContact : ''}</small>
                    </td>
                    <td data-label="Relief Center">${request.reliefCenterName}</td>
                    <td data-label="Requested Items">
                      <div class="items-list">
                        <c:forEach var="item" items="${request.items}" varStatus="status">
                          ${item.itemName} (${item.quantity})<c:if test="${!status.last}">, </c:if>
                        </c:forEach>
                      </div>
                    </td>
                    <td data-label="Notes">${request.specialNotes != null ? request.specialNotes : '-'}</td>
                    <td data-label="Submitted Date">
                      <fmt:formatDate value="${request.submittedAt}" pattern="yyyy-MM-dd HH:mm" />
                    </td>
                    <td data-label="Approved Date">
                      <fmt:formatDate value="${request.approvedAt}" pattern="yyyy-MM-dd HH:mm" />
                    </td>
                  </tr>
                </c:forEach>
              </tbody>
            </table>
          </div>
        </c:when>
        <c:otherwise>
          <div class="empty-state">
            <i data-lucide="inbox" style="width:48px;height:48px;margin-bottom:1rem;"></i>
            <p>No approved donation requests yet.</p>
          </div>
        </c:otherwise>
      </c:choose>
    </div>

  <!-- Donation Request Modal -->
  <div class="modal fade" id="donationModal" tabindex="-1" aria-labelledby="donationModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-centered">
      <div class="modal-content">
        <div class="modal-header">
          <h5 class="modal-title" id="donationModalLabel">Create Donation Request</h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
        </div>
        <div class="modal-body">
          <form id="donationRequestForm" novalidate>
            <div class="mb-3">
              <label for="packageCategorySelect" class="form-label">Package Category</label>
              <select id="packageCategorySelect" class="form-select">
                <option value="pregnant">Pregnant Women</option>
                <option value="elderly">Elderly (50+)</option>
                <option value="children">Children (5-17 yrs)</option>
                <option value="toddlers">Toddlers (1-4 yrs)</option>
                <option value="adults">Adults (18-49 yrs)</option>
              </select>
            </div>

            <div class="row">
              <div class="col-md-6 mb-3">
                <label for="headCountInput" class="form-label">Head Count</label>
                <input type="number" id="headCountInput" class="form-control" min="1" step="1" placeholder="Enter number of people">
              </div>

              <div class="col-md-6 mb-3">
                <label for="daysInput" class="form-label">Duration (Days)</label>
                <input type="number" id="daysInput" class="form-control" min="1" step="1" placeholder="Enter number of days">
              </div>
            </div>

            <div class="mb-3">
              <label class="form-label">Calculation Results</label>
              <div id="calculationResults" class="border rounded p-3" style="min-height:80px;">
                <!-- Calculation output will be injected here -->
              </div>
            </div>
          </form>
        </div>

        <div class="modal-footer">
          <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
          <button type="button" id="calculateBtn" class="btn btn-primary">Calculate Requirements</button>
          <button type="button" id="submitRequestBtn" class="btn" style="display:none; background-color: #198754; color: white; border: none; padding: 0.375rem 0.75rem; border-radius: 0.25rem;">Confirm & Submit</button>
        </div>
      </div>
    </div>
  </div>

  </jsp:body>
</layout:grama-niladhari-dashboard>
