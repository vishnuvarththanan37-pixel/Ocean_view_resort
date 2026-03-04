<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "reservations" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null || (!"ADMIN".equalsIgnoreCase(currentUser.getRole().name()) &&
            !"STAFF".equalsIgnoreCase(currentUser.getRole().name()))) { response.sendRedirect(request.getContextPath()
            + "/admin/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>All Reservations - Admin - OceanView</title>
                <jsp:include page="includes/head.jsp" />
            </head>

            <body class="min-h-screen bg-slate-50 text-slate-900 flex flex-col">
                <jsp:include page="includes/header.jsp" />

                <div class="flex flex-1 overflow-hidden">
                    <jsp:include page="includes/sidebar.jsp" />

                    <main class="flex-1 overflow-auto bg-slate-50 p-6 print:p-0">
                        <div class="text-slate-900 print:hidden">
                            <!-- Header -->
                            <div class="flex items-center justify-between mb-6">
                                <div>
                                    <h2 class="text-xl font-bold">All Reservations</h2>
                                    <p class="text-xs text-slate-500 mt-1">Dashboard › Reservations — <span
                                            id="total-count">0</span> total</p>
                                </div>
                                <a href="${pageContext.request.contextPath}/admin/reservations/add.jsp"
                                    class="inline-flex items-center gap-2 rounded-lg bg-primary px-4 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 transition shadow">
                                    + New Reservation
                                </a>
                            </div>

                            <div id="error-msg"
                                class="hidden mb-4 rounded-lg bg-red-50 border border-red-200 p-3 text-sm text-red-700 flex gap-2">
                            </div>
                            <div id="success-msg"
                                class="hidden mb-4 rounded-lg bg-emerald-50 border border-emerald-200 p-3 text-sm text-emerald-700 flex gap-2">
                            </div>

                            <!-- Cancel Confirmation Modal -->
                            <div id="cancel-modal"
                                class="hidden fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
                                <div
                                    class="bg-white rounded-2xl border border-slate-200 shadow-2xl w-full max-w-md p-6">
                                    <div class="flex items-center gap-3 mb-4">
                                        <span class="text-3xl">🚫</span>
                                        <h3 class="text-base font-bold text-slate-900">Cancel Reservation</h3>
                                    </div>
                                    <p class="text-sm text-slate-600 mb-2">Are you sure you want to cancel the following
                                        reservation?</p>
                                    <div
                                        class="rounded-lg bg-slate-50 border border-slate-200 p-4 mb-5 text-sm space-y-1">
                                        <p><span class="text-slate-500 text-xs">Reservation ID</span><br><strong
                                                class="text-slate-900" id="cancel-id"></strong></p>
                                        <p><span class="text-slate-500 text-xs">Guest</span><br><strong
                                                class="text-slate-900" id="cancel-guest"></strong></p>
                                        <p><span class="text-slate-500 text-xs">Dates</span><br><strong
                                                class="text-slate-900" id="cancel-dates"></strong></p>
                                        <p><span class="text-slate-500 text-xs">Total Cost</span><br><strong
                                                class="text-primary" id="cancel-cost"></strong></p>
                                    </div>
                                    <p
                                        class="text-xs text-amber-600 bg-amber-50 border border-amber-200 rounded-lg px-3 py-2 mb-5">
                                        ⚠? This action cannot be undone. The reservation status will be set to
                                        <strong>Cancelled</strong>.
                                    </p>
                                    <div class="flex gap-3">
                                        <button onclick="closeCancel()" id="btn-cancel-no"
                                            class="flex-1 rounded-lg border border-slate-200 bg-white px-4 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">Keep
                                            Reservation</button>
                                        <button onclick="confirmCancel()" id="btn-cancel-yes"
                                            class="flex-1 rounded-lg bg-red-600 px-4 py-2.5 text-sm font-semibold text-white hover:bg-red-700 transition">Yes,
                                            Cancel It</button>
                                    </div>
                                </div>
                            </div>

                            <!-- Approve Modal -->
                            <div id="approve-modal"
                                class="hidden fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
                                <div
                                    class="bg-white rounded-2xl border border-slate-200 shadow-2xl w-full max-w-md p-6">
                                    <div class="flex items-center gap-3 mb-4">
                                        <span class="text-3xl">✅</span>
                                        <h3 class="text-base font-bold text-slate-900">Confirm Reservation</h3>
                                    </div>
                                    <p class="text-sm text-slate-600 mb-2">Approve this reservation and mark it as
                                        <strong>CONFIRMED</strong>?</p>
                                    <div
                                        class="rounded-lg bg-slate-50 border border-slate-200 p-4 mb-5 text-sm space-y-1">
                                        <p><span class="text-slate-500 text-xs">Reservation ID</span><br><strong
                                                class="text-slate-900" id="app-id"></strong></p>
                                        <p><span class="text-slate-500 text-xs">Guest</span><br><strong
                                                class="text-slate-900" id="app-guest"></strong></p>
                                        <p><span class="text-slate-500 text-xs">Dates</span><br><strong
                                                class="text-slate-900" id="app-dates"></strong></p>
                                        <p><span class="text-slate-500 text-xs">Total Cost</span><br><strong
                                                class="text-primary" id="app-cost"></strong></p>
                                    </div>
                                    <p
                                        class="text-xs text-emerald-700 bg-emerald-50 border border-emerald-200 rounded-lg px-3 py-2 mb-5">
                                        Once confirmed, the customer will see this booking as <strong>CONFIRMED</strong>
                                        in their portal.
                                    </p>
                                    <div class="flex gap-3">
                                        <button onclick="closeApprove()" id="btn-app-no"
                                            class="flex-1 rounded-lg border border-slate-200 bg-white px-4 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">Not
                                            Now</button>
                                        <button onclick="confirmApprove()" id="btn-app-yes"
                                            class="flex-1 rounded-lg bg-emerald-600 px-4 py-2.5 text-sm font-semibold text-white hover:bg-emerald-700 transition">Yes,
                                            Confirm</button>
                                    </div>
                                </div>
                            </div>

                            <!-- Filters -->
                            <div class="bg-white border border-slate-200 rounded-xl p-4 mb-5 shadow-sm">
                                <div class="flex flex-wrap gap-3">
                                    <select id="search-type"
                                        class="rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60">
                                        <option value="all">All</option>
                                        <option value="reservationId">By ID</option>
                                        <option value="guestName">By Guest</option>
                                    </select>
                                    <input id="search-term" placeholder="Search..."
                                        class="hidden flex-1 min-w-[180px] rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-primary/60" />
                                    <select id="status-filter"
                                        class="rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60">
                                        <option value="all">All Statuses</option>
                                        <option value="confirmed">Confirmed</option>
                                        <option value="pending">Pending</option>
                                        <option value="cancelled">Cancelled</option>
                                    </select>
                                    <button id="btn-search"
                                        class="hidden rounded-lg bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary/90 transition">?
                                        Search</button>
                                    <button onclick="clearSearch()"
                                        class="rounded-lg border border-slate-300 bg-white px-4 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">↻
                                        Reset</button>
                                </div>
                            </div>

                            <div id="loading" class="py-16 text-center text-slate-500 text-sm">Loading reservations...
                            </div>

                            <div id="table-container"
                                class="hidden overflow-x-auto rounded-xl border border-slate-200 bg-white">
                                <table class="min-w-full text-sm text-left text-slate-700">
                                    <thead
                                        class="bg-slate-50 text-xs uppercase text-slate-500 border-b border-slate-200">
                                        <tr>
                                            <th class="px-4 py-3">#ID</th>
                                            <th class="px-4 py-3">Guest</th>
                                            <th class="px-4 py-3">Contact</th>
                                            <th class="px-4 py-3">Room</th>
                                            <th class="px-4 py-3">Check-in</th>
                                            <th class="px-4 py-3">Check-out</th>
                                            <th class="px-4 py-3 text-center">Nights</th>
                                            <th class="px-4 py-3 text-right">Total</th>
                                            <th class="px-4 py-3 text-center">Status</th>
                                            <th class="px-4 py-3 text-right">Actions</th>
                                        </tr>
                                    </thead>
                                    <tbody id="table-body">
                                        <!-- Dynamic rows -->
                                    </tbody>
                                </table>
                            </div>

                            <!-- Pagination -->
                            <div id="pagination" class="hidden flex items-center justify-between mt-4">
                                <p class="text-xs text-slate-500">Page <span id="page-current">1</span> of <span
                                        id="page-total">1</span></p>
                                <div class="flex gap-1.5">
                                    <button id="btn-prev" onclick="changePage(-1)"
                                        class="rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs text-slate-700 hover:bg-slate-50 disabled:opacity-40 transition">?
                                        Prev</button>
                                    <button id="btn-next" onclick="changePage(1)"
                                        class="rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs text-slate-700 hover:bg-slate-50 disabled:opacity-40 transition">Next
                                        →</button>
                                </div>
                            </div>

                            <div id="no-data"
                                class="hidden rounded-xl border border-slate-200 bg-white py-20 text-center text-slate-500">
                                <p class="text-sm font-semibold text-slate-600 mb-1">No reservations found</p>
                                <a href="${pageContext.request.contextPath}/admin/reservations/add.jsp"
                                    class="mt-4 rounded-lg bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary/90 transition inline-block">
                                    + Create First Reservation
                                </a>
                            </div>
                        </div>
                    </main>
                </div>

                <!-- Script logic -->
                <script>
                    const API_URL = '${pageContext.request.contextPath}';
                    const SESSION_ID = '<%= session.getId() %>';

                    let allData = [];
                    let filteredData = [];
                    let currentPage = 1;
                    const PAGE_SIZE = 10;
                    let targetRes = null;

                    const fmtDate = (d) => d ? new Date(d).toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' }) : '—';
                    const nights = (ci, co) => (ci && co) ? Math.max(1, Math.round((new Date(co).getTime() - new Date(ci).getTime()) / 86400000)) : 0;
                    const fmtMoney = v => 'LKR ' + (Number(v) || 0).toLocaleString(undefined, { minimumFractionDigits: 2 });

                    const statusCls = (s) => {
                        if (s === 'confirmed') return 'bg-emerald-50 text-emerald-700 border-emerald-200';
                        if (s === 'pending') return 'bg-amber-50 text-amber-700 border-amber-200';
                        return 'bg-slate-100 text-slate-600 border-slate-300';
                    };

                    async function loadReservations() {
                        document.getElementById('loading').classList.remove('hidden');
                        document.getElementById('table-container').classList.add('hidden');
                        document.getElementById('pagination').classList.add('hidden');
                        document.getElementById('no-data').classList.add('hidden');

                        try {
                            const res = await fetch(API_URL + '/reservations/all', {
                                headers: { 'Session-Id': SESSION_ID }
                            });
                            const data = await res.json();
                            allData = data.reservations || data || [];
                            // Sort descending
                            allData.sort((a, b) => b.reservationId - a.reservationId);
                            document.getElementById('total-count').innerText = allData.length;
                            applyFilters();
                        } catch (e) {
                            showError('Failed to load reservations');
                        } finally {
                            document.getElementById('loading').classList.add('hidden');
                        }
                    }

                    function applyFilters() {
                        const stype = document.getElementById('search-type').value;
                        const sterm = document.getElementById('search-term').value.toLowerCase();
                        const sfilter = document.getElementById('status-filter').value;

                        filteredData = allData.filter(r => {
                            if (sfilter !== 'all' && r.status !== sfilter) return false;
                            if (stype === 'reservationId' && sterm && !String(r.reservationId).includes(sterm)) return false;
                            if (stype === 'guestName' && sterm && !(r.guestName || '').toLowerCase().includes(sterm)) return false;
                            return true;
                        });

                        currentPage = 1;
                        renderTable();
                    }

                    function renderTable() {
                        if (filteredData.length === 0) {
                            document.getElementById('table-container').classList.add('hidden');
                            document.getElementById('pagination').classList.add('hidden');
                            document.getElementById('no-data').classList.remove('hidden');
                            return;
                        }

                        document.getElementById('no-data').classList.add('hidden');
                        document.getElementById('table-container').classList.remove('hidden');

                        const totalPages = Math.ceil(filteredData.length / PAGE_SIZE) || 1;
                        document.getElementById('pagination').classList.remove('hidden');
                        document.getElementById('page-current').innerText = currentPage;
                        document.getElementById('page-total').innerText = totalPages;

                        document.getElementById('btn-prev').disabled = currentPage === 1;
                        document.getElementById('btn-next').disabled = currentPage === totalPages;

                        const start = (currentPage - 1) * PAGE_SIZE;
                        const paged = filteredData.slice(start, start + PAGE_SIZE);

                        const tbody = document.getElementById('table-body');
                        tbody.innerHTML = '';

                        paged.forEach(r => {
                            const tr = document.createElement('tr');
                            tr.className = 'border-b border-slate-100 last:border-0 hover:bg-slate-50 transition';

                            let actions = `
                    <a href="${pageContext.request.contextPath}/admin/billing.jsp?id=` + r.reservationId + `" class="inline-block rounded-lg border border-emerald-200 bg-emerald-50 px-2.5 py-1 text-xs font-semibold text-emerald-700 hover:bg-emerald-100 transition mr-1">🧾 Bill</a>
                    <a href="${pageContext.request.contextPath}/admin/reservations/edit.jsp?id=` + r.reservationId + `" class="inline-block rounded-lg border border-slate-200 bg-white px-2.5 py-1 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition mr-1">?? Edit</a>
                `;

                            if (r.status === 'pending') {
                                actions += `<button onclick='openApprove(` + JSON.stringify(r).replace(/'/g, "\\'") + `)' class="inline-block rounded-lg border border-emerald-200 bg-emerald-50 px-2.5 py-1 text-xs font-semibold text-emerald-700 hover:bg-emerald-100 transition mr-1">✅ Approve</button>`;
                            }
                            if (r.status !== 'cancelled') {
                                actions += `<button onclick='openCancel(` + JSON.stringify(r).replace(/'/g, "\\'") + `)' class="inline-block rounded-lg border border-red-200 bg-red-50 px-2.5 py-1 text-xs font-semibold text-red-600 hover:bg-red-100 transition">🚫 Cancel</button>`;
                            }

                            tr.innerHTML = `
                    <td class="px-4 py-3 font-mono text-slate-400 text-xs">#`+ r.reservationId + `</td>
                    <td class="px-4 py-3">
                        <div class="font-medium text-slate-900">`+ (r.guestName || '') + `</div>
                        <div class="text-xs text-slate-500 truncate max-w-[130px]">`+ (r.address || '') + `</div>
                    </td>
                    <td class="px-4 py-3 text-slate-500 text-xs">`+ (r.contactNumber || '') + `</td>
                    <td class="px-4 py-3"><span class="bg-slate-100 px-2 py-0.5 rounded text-xs">?? `+ (r.roomType || '') + `</span></td>
                    <td class="px-4 py-3 text-xs text-slate-600">`+ fmtDate(r.checkIn) + `</td>
                    <td class="px-4 py-3 text-xs text-slate-600">`+ fmtDate(r.checkOut) + `</td>
                    <td class="px-4 py-3 text-center text-slate-500">`+ nights(r.checkIn, r.checkOut) + `</td>
                    <td class="px-4 py-3 text-right font-semibold text-slate-900">`+ fmtMoney(r.totalCost) + `</td>
                    <td class="px-4 py-3 text-center">
                        <span class="inline-flex items-center rounded-full px-2 py-0.5 text-xs font-semibold border `+ statusCls(r.status) + `">
                            `+ (r.status || '').toUpperCase() + `
                        </span>
                    </td>
                    <td class="px-4 py-3 text-right">`+ actions + `</td>
                `;
                            tbody.appendChild(tr);
                        });
                    }

                    function changePage(delta) {
                        currentPage += delta;
                        renderTable();
                    }

                    function showMessage(type, msg) {
                        const err = document.getElementById('error-msg');
                        const suc = document.getElementById('success-msg');
                        err.classList.add('hidden');
                        suc.classList.add('hidden');
                        if (type === 'error') {
                            err.innerHTML = '⚠? ' + msg;
                            err.classList.remove('hidden');
                        } else if (type === 'success') {
                            suc.innerHTML = '✅ ' + msg;
                            suc.classList.remove('hidden');
                            setTimeout(() => suc.classList.add('hidden'), 4000);
                        }
                    }
                    function showError(msg) { showMessage('error', msg); }

                    // --- Filters Logic ---
                    document.getElementById('search-type').addEventListener('change', e => {
                        const term = document.getElementById('search-term');
                        const btn = document.getElementById('btn-search');
                        if (e.target.value === 'all') {
                            term.classList.add('hidden');
                            term.value = '';
                            btn.classList.add('hidden');
                            applyFilters();
                        } else {
                            term.classList.remove('hidden');
                            btn.classList.remove('hidden');
                        }
                    });
                    document.getElementById('status-filter').addEventListener('change', applyFilters);
                    document.getElementById('btn-search').addEventListener('click', applyFilters);

                    function clearSearch() {
                        document.getElementById('search-type').value = 'all';
                        document.getElementById('search-term').value = '';
                        document.getElementById('status-filter').value = 'all';
                        document.getElementById('search-term').classList.add('hidden');
                        document.getElementById('btn-search').classList.add('hidden');
                        applyFilters();
                    }

                    // --- Cancel Action ---
                    function openCancel(r) {
                        targetRes = r;
                        document.getElementById('error-msg').classList.add('hidden');
                        document.getElementById('cancel-id').innerText = '#' + r.reservationId;
                        document.getElementById('cancel-guest').innerText = r.guestName;
                        document.getElementById('cancel-dates').innerText = fmtDate(r.checkIn) + ' → ' + fmtDate(r.checkOut);
                        document.getElementById('cancel-cost').innerText = fmtMoney(r.totalCost);
                        document.getElementById('cancel-modal').classList.remove('hidden');
                    }
                    function closeCancel() {
                        targetRes = null;
                        document.getElementById('cancel-modal').classList.add('hidden');
                    }
                    async function confirmCancel() {
                        if (!targetRes) return;
                        const btnYes = document.getElementById('btn-cancel-yes');
                        const btnNo = document.getElementById('btn-cancel-no');
                        btnYes.disabled = true; btnNo.disabled = true;
                        btnYes.innerText = 'Cancelling...';

                        try {
                            const res = await fetch(API_URL + '/reservations/cancel/' + targetRes.reservationId, {
                                method: 'PUT',
                                headers: { 'Session-Id': SESSION_ID }
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message || 'Failed to cancel');
                            showMessage('success', 'Reservation #' + targetRes.reservationId + ' cancelled successfully');
                            closeCancel();
                            loadReservations();
                        } catch (e) {
                            showError(e.message || 'Failed to cancel reservation');
                            closeCancel();
                        } finally {
                            btnYes.disabled = false; btnNo.disabled = false;
                            btnYes.innerText = 'Yes, Cancel It';
                        }
                    }

                    // --- Approve Action ---
                    function openApprove(r) {
                        targetRes = r;
                        document.getElementById('error-msg').classList.add('hidden');
                        document.getElementById('app-id').innerText = '#' + r.reservationId;
                        document.getElementById('app-guest').innerText = r.guestName;
                        document.getElementById('app-dates').innerText = fmtDate(r.checkIn) + ' → ' + fmtDate(r.checkOut);
                        document.getElementById('app-cost').innerText = fmtMoney(r.totalCost);
                        document.getElementById('approve-modal').classList.remove('hidden');
                    }
                    function closeApprove() {
                        targetRes = null;
                        document.getElementById('approve-modal').classList.add('hidden');
                    }
                    async function confirmApprove() {
                        if (!targetRes) return;
                        const btnYes = document.getElementById('btn-app-yes');
                        const btnNo = document.getElementById('btn-app-no');
                        btnYes.disabled = true; btnNo.disabled = true;
                        btnYes.innerText = 'Confirming...';

                        try {
                            const res = await fetch(API_URL + '/reservations/confirm/' + targetRes.reservationId, {
                                method: 'PUT',
                                headers: { 'Session-Id': SESSION_ID }
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message || 'Failed to confirm');
                            showMessage('success', 'Reservation #' + targetRes.reservationId + ' confirmed successfully');
                            closeApprove();
                            loadReservations();
                        } catch (e) {
                            showError(e.message || 'Failed to confirm reservation');
                            closeApprove();
                        } finally {
                            btnYes.disabled = false; btnNo.disabled = false;
                            btnYes.innerText = 'Yes, Confirm';
                        }
                    }

                    document.addEventListener('DOMContentLoaded', loadReservations);
                </script>
            </body>

            </html>
