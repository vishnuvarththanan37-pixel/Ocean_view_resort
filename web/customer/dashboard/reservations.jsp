<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "reservations" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null) { response.sendRedirect(request.getContextPath() + "/customer/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>My Reservations - OceanView</title>
                <jsp:include page="includes/head.jsp" />
                <style>
                    .hidden {
                        display: none !important;
                    }
                </style>
            </head>

            <body class="bg-slate-50 text-slate-900 flex flex-col min-h-screen">
                <jsp:include page="includes/header.jsp" />

                <main class="flex-1 w-full max-w-7xl mx-auto px-6 py-8 flex gap-8">
                    <!-- Sidebar -->
                    <jsp:include page="includes/sidebar.jsp" />

                    <!-- Content -->
                    <section class="flex-1">
                        <!-- Header -->
                        <div class="flex flex-wrap items-center justify-between mb-6 gap-4">
                            <div>
                                <h2 class="text-xl font-bold">My Reservations</h2>
                                <p class="text-xs text-slate-500 mt-1" id="total-count">Dashboard â€º Reservations</p>
                            </div>
                            <a href="${pageContext.request.contextPath}/customer/reservations/add.jsp"
                                class="inline-flex items-center gap-2 rounded-lg bg-primary px-4 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 transition shadow">
                                + Book a Room
                            </a>
                        </div>

                        <!-- Messages -->
                        <div id="errorMsg"
                            class="hidden mb-4 rounded-lg bg-red-50 border border-red-200 p-3 text-sm text-red-700 flex gap-2">
                        </div>
                        <div id="successMsg"
                            class="hidden mb-4 rounded-lg bg-emerald-50 border border-emerald-200 p-3 text-sm text-emerald-700 flex gap-2">
                        </div>

                        <!-- Filters -->
                        <div
                            class="bg-white border border-slate-200 rounded-xl p-4 mb-5 shadow-sm flex flex-wrap gap-3">
                            <input type="text" id="searchInput" oninput="applyFilter()"
                                placeholder="Search by name or ID..."
                                class="flex-1 min-w-[180px] rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-primary/60" />
                            <select id="statusFilter" onchange="applyFilter()"
                                class="rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60">
                                <option value="all">All Statuses</option>
                                <option value="confirmed">Confirmed</option>
                                <option value="pending">Pending</option>
                                <option value="cancelled">Cancelled</option>
                            </select>
                            <button onclick="resetFilters()"
                                class="rounded-lg border border-slate-300 bg-white px-4 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">
                                â†» Reset
                            </button>
                            <p class="self-center text-xs text-slate-500 w-full" id="showing-count"></p>
                        </div>

                        <div id="loading" class="py-16 text-center text-slate-500 text-sm">
                            <div class="text-4xl mb-3">â?³</div>Loading your reservations...
                        </div>

                        <!-- Reservations List -->
                        <div id="reservations-container" class="space-y-4 hidden"></div>

                        <!-- Pagination -->
                        <div id="pagination" class="flex items-center justify-between mt-5 hidden">
                            <p class="text-xs text-slate-500" id="page-info"></p>
                            <div class="flex gap-1.5">
                                <button id="btn-prev" onclick="changePage(-1)"
                                    class="rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 disabled:opacity-40 transition">â†?
                                    Prev</button>
                                <button id="btn-next" onclick="changePage(1)"
                                    class="rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 disabled:opacity-40 transition">Next
                                    â†’</button>
                            </div>
                        </div>

                        <!-- Empty State -->
                        <div id="empty-state"
                            class="hidden rounded-2xl border border-slate-200 bg-white py-24 text-center shadow-sm">
                            <div class="text-5xl mb-4">ðŸ›?ï¸?</div>
                            <p class="text-lg font-semibold text-slate-700 mb-2">No Reservations Yet</p>
                            <p class="text-sm text-slate-500 mb-6">Book your first room and enjoy a premium stay at
                                Ocean View Resort.</p>
                            <a href="${pageContext.request.contextPath}/customer/reservations/add.jsp"
                                class="rounded-lg bg-primary px-5 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 transition shadow inline-block">
                                + Make First Reservation
                            </a>
                        </div>

                        <div id="empty-filter-state"
                            class="hidden py-12 text-center text-slate-500 rounded-2xl border border-slate-200 bg-white">
                            <p class="text-sm font-semibold">No reservations match your filter.</p>
                            <button onclick="resetFilters()" class="mt-3 text-xs text-primary hover:underline">Clear
                                filters</button>
                        </div>
                    </section>
                </main>

                <!-- Cancel Modal -->
                <div id="cancel-modal"
                    class="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4 hidden">
                    <div class="bg-white rounded-2xl border border-slate-200 shadow-2xl w-full max-w-md p-6">
                        <div class="flex items-center gap-3 mb-4">
                            <span class="text-3xl">ðŸš«</span>
                            <h3 class="text-base font-bold text-slate-900">Cancel Reservation</h3>
                        </div>
                        <p class="text-sm text-slate-600 mb-3">Are you sure you want to cancel this reservation?</p>
                        <div class="rounded-lg bg-slate-50 border border-slate-200 p-4 mb-4 text-sm space-y-1.5"
                            id="cancel-details"></div>
                        <p class="text-xs text-amber-600 bg-amber-50 border border-amber-200 rounded-lg px-3 py-2 mb-5">
                            âš ï¸? This action cannot be undone. The reservation will be marked as
                            <strong>Cancelled</strong>.
                        </p>
                        <div class="flex gap-3">
                            <button onclick="closeCancel()" id="btn-keep"
                                class="flex-1 rounded-lg border border-slate-200 bg-white px-4 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition disabled:opacity-60">
                                Keep It
                            </button>
                            <button onclick="confirmCancel()" id="btn-confirm-cancel"
                                class="flex-1 rounded-lg bg-red-600 px-4 py-2.5 text-sm font-semibold text-white hover:bg-red-700 transition disabled:opacity-60">
                                Yes, Cancel
                            </button>
                        </div>
                    </div>
                </div>

                <script>
                    const API_URL = '${pageContext.request.contextPath}';
                    const SESSION_ID = '<%= session.getId() %>';

                    let allReservations = [];
                    let filteredList = [];
                    let currentPage = 1;
                    const PAGE_SIZE = 8;
                    let cancelTargetId = null;

                    const fmt = (d) => d ? new Date(d).toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' }) : 'â€”';
                    const nights = (ci, co) => ci && co ? Math.max(1, Math.round((new Date(co).getTime() - new Date(ci).getTime()) / 86400000)) : 0;
                    const statusCls = (s) => {
                        if (s === 'confirmed') return 'bg-emerald-50 text-emerald-700 border-emerald-200';
                        if (s === 'pending') return 'bg-amber-50 text-amber-700 border-amber-200';
                        return 'bg-slate-100 text-slate-600 border-slate-200';
                    };

                    async function loadReservations() {
                        document.getElementById('loading').classList.remove('hidden');
                        document.getElementById('reservations-container').classList.add('hidden');
                        document.getElementById('empty-state').classList.add('hidden');

                        try {
                            const res = await fetch(API_URL + '/reservations/all', {
                                headers: { 'Session-Id': SESSION_ID }
                            });
                            const d = await res.json();
                            allReservations = d.reservations || [];
                            document.getElementById('total-count').innerText = 'Dashboard â€º Reservations â€” ' + allReservations.length + ' total';
                            applyFilter();
                        } catch (e) {
                            showError('Failed to load reservations');
                        } finally {
                            document.getElementById('loading').classList.add('hidden');
                        }
                    }

                    function applyFilter() {
                        const status = document.getElementById('statusFilter').value;
                        const term = document.getElementById('searchInput').value.trim().toLowerCase();

                        filteredList = allReservations;
                        if (status !== 'all') {
                            filteredList = filteredList.filter(r => r.status === status);
                        }
                        if (term) {
                            filteredList = filteredList.filter(r =>
                                (r.guestName && r.guestName.toLowerCase().includes(term)) ||
                                String(r.reservationId).includes(term)
                            );
                        }

                        currentPage = 1;
                        renderList();
                    }

                    function resetFilters() {
                        document.getElementById('statusFilter').value = 'all';
                        document.getElementById('searchInput').value = '';
                        applyFilter();
                    }

                    function changePage(delta) {
                        const maxPage = Math.ceil(filteredList.length / PAGE_SIZE);
                        const newPage = currentPage + delta;
                        if (newPage >= 1 && newPage <= maxPage) {
                            currentPage = newPage;
                            renderList();
                        }
                    }

                    function renderList() {
                        const maxPage = Math.ceil(filteredList.length / PAGE_SIZE);
                        document.getElementById('showing-count').innerText = 'Showing ' + filteredList.length + ' of ' + allReservations.length;

                        if (allReservations.length === 0) {
                            document.getElementById('empty-state').classList.remove('hidden');
                            document.getElementById('reservations-container').classList.add('hidden');
                            document.getElementById('pagination').classList.add('hidden');
                            document.getElementById('empty-filter-state').classList.add('hidden');
                            return;
                        }

                        if (filteredList.length === 0) {
                            document.getElementById('empty-state').classList.add('hidden');
                            document.getElementById('reservations-container').classList.add('hidden');
                            document.getElementById('pagination').classList.add('hidden');
                            document.getElementById('empty-filter-state').classList.remove('hidden');
                            return;
                        }

                        document.getElementById('empty-state').classList.add('hidden');
                        document.getElementById('empty-filter-state').classList.add('hidden');
                        document.getElementById('reservations-container').classList.remove('hidden');

                        const start = (currentPage - 1) * PAGE_SIZE;
                        const paged = filteredList.slice(start, start + PAGE_SIZE);
                        const container = document.getElementById('reservations-container');

                        container.innerHTML = paged.map(r => {
                            const advance = Number(r.advancePayment) || 0;
                            const total = Number(r.totalCost) || 0;
                            const balance = total - advance;
                            const pct = total > 0 ? Math.min(100, (advance / total) * 100) : 0;
                            const n = nights(r.checkIn, r.checkOut);

                            let html = '<div class="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm hover:border-primary/30 transition">';
                            html += '<div class="flex flex-wrap items-start justify-between gap-4">';

                            // Left
                            html += '<div class="flex-1 min-w-0">';
                            html += '<div class="flex items-center gap-2 mb-2"><span class="font-mono text-xs text-slate-400">#' + r.reservationId + '</span>';
                            html += '<span class="inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-semibold border ' + statusCls(r.status) + '">' + r.status.toUpperCase() + '</span></div>';
                            html += '<h3 class="font-bold text-slate-900 text-base mb-1">ðŸ›?ï¸? ' + (r.roomType || 'Room') + '</h3>';
                            html += '<div class="flex flex-wrap gap-4 text-xs text-slate-600"><span>ðŸ‘¤ ' + (r.guestName || '') + '</span><span>ðŸ“ž ' + (r.contactNumber || '') + '</span></div>';
                            html += '<div class="mt-2 flex flex-wrap gap-4 text-xs text-slate-600"><span>ðŸ“… Check-in: <strong class="text-slate-800">' + fmt(r.checkIn) + '</strong></span>';
                            html += '<span>ðŸ“… Check-out: <strong class="text-slate-800">' + fmt(r.checkOut) + '</strong></span>';
                            html += '<span>ðŸŒ™ ' + n + ' night(s)</span></div>';
                            html += '</div>';

                            // Right
                            html += '<div class="text-right min-w-[160px]">';
                            html += '<p class="text-xs text-slate-500 mb-1">Total Cost</p>';
                            html += '<p class="text-xl font-bold text-slate-900">LKR ' + total.toLocaleString(undefined, { minimumFractionDigits: 2 }) + '</p>';
                            if (advance > 0) html += '<p class="text-xs text-emerald-600 mt-0.5">Advance: LKR ' + advance.toLocaleString(undefined, { minimumFractionDigits: 2 }) + '</p>';
                            if (balance > 0 && r.status !== 'cancelled') html += '<p class="text-xs text-amber-600 mt-0.5">Balance: LKR ' + balance.toLocaleString(undefined, { minimumFractionDigits: 2 }) + '</p>';
                            if (balance <= 0 && r.status !== 'cancelled') html += '<p class="text-xs text-emerald-600 mt-0.5">âœ… Fully Paid</p>';
                            html += '</div></div>';

                            // Progress
                            if (total > 0 && r.status !== 'cancelled') {
                                html += '<div class="mt-4"><div class="flex justify-between text-[11px] text-slate-500 mb-1"><span>Payment Progress</span><span>' + pct.toFixed(0) + '% paid</span></div>';
                                html += '<div class="h-1.5 rounded-full bg-slate-100 overflow-hidden"><div class="h-full rounded-full transition-all ' + (pct >= 100 ? 'bg-emerald-500' : 'bg-primary') + '" style="width:' + pct + '%"></div></div></div>';
                            }

                            // Actions
                            html += '<div class="mt-4 flex flex-wrap gap-2 border-t border-slate-100 pt-4">';
                            html += '<a href="${pageContext.request.contextPath}/customer/dashboard/reservations/bill.jsp?id=' + r.reservationId + '" class="inline-flex items-center gap-1.5 rounded-lg border border-emerald-200 bg-emerald-50 px-3 py-1.5 text-xs font-semibold text-emerald-700 hover:bg-emerald-100 transition">ðŸ§¾ View Bill</a>';
                            if (r.status !== 'cancelled') {
                                html += '<a href="${pageContext.request.contextPath}/customer/reservations/edit.jsp?id=' + r.reservationId + '" class="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition">âœ?ï¸? Edit</a>';
                                html += '<button onclick="openCancel(' + r.reservationId + ')" class="inline-flex items-center gap-1.5 rounded-lg border border-red-200 bg-red-50 px-3 py-1.5 text-xs font-semibold text-red-600 hover:bg-red-100 transition">ðŸš« Cancel</button>';
                            }
                            html += '</div></div>';

                            return html;
                        }).join('');

                        // Pagination UI
                        if (maxPage > 1) {
                            document.getElementById('pagination').classList.remove('hidden');
                            document.getElementById('page-info').innerText = 'Page ' + currentPage + ' of ' + maxPage;
                            document.getElementById('btn-prev').disabled = currentPage === 1;
                            document.getElementById('btn-next').disabled = currentPage === maxPage;
                        } else {
                            document.getElementById('pagination').classList.add('hidden');
                        }
                    }

                    // Error / Success handling
                    function showError(msg) {
                        const el = document.getElementById('errorMsg');
                        el.innerHTML = 'âš ï¸? ' + msg;
                        el.classList.remove('hidden');
                        setTimeout(() => el.classList.add('hidden'), 5000);
                    }
                    function showSuccess(msg) {
                        const el = document.getElementById('successMsg');
                        el.innerHTML = 'âœ… ' + msg;
                        el.classList.remove('hidden');
                        setTimeout(() => el.classList.add('hidden'), 5000);
                    }

                    // Cancel flow
                    function openCancel(id) {
                        const r = allReservations.find(x => x.reservationId === id);
                        if (!r) return;
                        cancelTargetId = id;

                        const total = Number(r.totalCost) || 0;
                        const advance = Number(r.advancePayment) || 0;

                        let html = '<p><span class="text-xs text-slate-500">Reservation</span><br /><strong class="text-slate-900">#' + r.reservationId + '</strong></p>';
                        html += '<p><span class="text-xs text-slate-500">Room Type</span><br /><strong class="text-slate-900">ðŸ›?ï¸? ' + (r.roomType || 'Room') + '</strong></p>';
                        html += '<p><span class="text-xs text-slate-500">Dates</span><br /><strong class="text-slate-900">' + fmt(r.checkIn) + ' â†’ ' + fmt(r.checkOut) + '</strong></p>';
                        html += '<p><span class="text-xs text-slate-500">Total Cost</span><br /><strong class="text-primary">LKR ' + total.toLocaleString(undefined, { minimumFractionDigits: 2 }) + '</strong></p>';
                        if (advance > 0) {
                            html += '<p><span class="text-xs text-slate-500">Advance Paid</span><br /><strong class="text-amber-600">LKR ' + advance.toLocaleString(undefined, { minimumFractionDigits: 2 }) + '</strong></p>';
                        }

                        document.getElementById('cancel-details').innerHTML = html;
                        document.getElementById('cancel-modal').classList.remove('hidden');
                    }

                    function closeCancel() {
                        cancelTargetId = null;
                        document.getElementById('cancel-modal').classList.add('hidden');
                    }

                    async function confirmCancel() {
                        if (!cancelTargetId) return;
                        document.getElementById('btn-keep').disabled = true;
                        document.getElementById('btn-confirm-cancel').disabled = true;
                        document.getElementById('btn-confirm-cancel').innerText = 'Cancelling...';

                        try {
                            const res = await fetch(API_URL + '/reservations/cancel/' + cancelTargetId, {
                                method: 'PUT',
                                headers: { 'Session-Id': SESSION_ID }
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message || 'Failed to cancel');

                            showSuccess('Reservation #' + cancelTargetId + ' cancelled successfully');
                            closeCancel();
                            loadReservations();
                        } catch (e) {
                            showError(e.message || 'Failed to cancel reservation');
                        } finally {
                            document.getElementById('btn-keep').disabled = false;
                            document.getElementById('btn-confirm-cancel').disabled = false;
                            document.getElementById('btn-confirm-cancel').innerText = 'Yes, Cancel';
                        }
                    }

                    document.addEventListener('DOMContentLoaded', loadReservations);
                </script>
            </body>

            </html>
