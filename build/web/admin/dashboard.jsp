<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "dashboard" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null || (!"ADMIN".equalsIgnoreCase(currentUser.getRole().name()) &&
            !"STAFF".equalsIgnoreCase(currentUser.getRole().name()))) { response.sendRedirect(request.getContextPath()
            + "/admin/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>Admin Dashboard - OceanView</title>
                <jsp:include page="includes/head.jsp" />
            </head>

            <body class="min-h-screen bg-slate-50 text-slate-900 flex flex-col">
                <jsp:include page="includes/header.jsp" />

                <div class="flex flex-1 overflow-hidden">
                    <jsp:include page="includes/sidebar.jsp" />

                    <main class="flex-1 overflow-auto bg-slate-50 p-6 print:p-0">
                        <div id="loading" class="py-20 text-center text-slate-400 text-sm">Loading latest metrics...
                        </div>

                        <div id="dashboard-content" class="hidden text-slate-900 space-y-6">
                            <!-- Header -->
                            <div
                                class="rounded-2xl border border-slate-200 bg-gradient-to-r from-white via-slate-50 to-slate-100 px-5 py-4 flex flex-col md:flex-row md:items-center md:justify-between gap-4 shadow-sm">
                                <div>
                                    <p class="text-[11px] uppercase tracking-[0.25em] text-slate-400">Overview</p>
                                    <h2 class="mt-1 text-2xl md:text-3xl font-semibold">Admin Analytics Dashboard</h2>
                                    <p class="mt-1 text-xs md:text-sm text-slate-500">Monitor reservations, room
                                        occupancy and revenue for <span class="text-primary font-medium">Ocean View
                                            Resort</span>.</p>
                                </div>
                                <div class="flex flex-wrap items-center gap-3 text-xs">
                                    <div
                                        class="flex items-center gap-2 rounded-full border border-emerald-100 bg-emerald-50 px-3 py-1.5">
                                        <span class="h-2 w-2 rounded-full bg-emerald-400 animate-pulse"></span>
                                        <span class="text-emerald-900/80">Online</span>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/admin/reservations/add.jsp"
                                        class="inline-flex items-center gap-2 rounded-full bg-primary px-5 py-2 text-sm font-semibold text-white shadow-lg shadow-primary/30 hover:bg-primary/90 transition">
                                        ＋ New Reservation
                                    </a>
                                </div>
                            </div>

                            <!-- KPI -->
                            <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
                                <div
                                    class="relative overflow-hidden rounded-2xl border border-slate-200 bg-white p-5 shadow-sm flex flex-col justify-between">
                                    <div class="flex items-start justify-between gap-3 mb-4">
                                        <div>
                                            <p class="text-[11px] uppercase tracking-[0.2em] text-slate-400">
                                                Reservations</p>
                                            <p class="text-xs text-slate-500">Total in system</p>
                                        </div>
                                        <div
                                            class="h-10 w-10 rounded-xl bg-primary/5 flex items-center justify-center text-primary">
                                            <i class="fa-solid fa-clipboard-list text-sm"></i>
                                        </div>
                                    </div>
                                    <div>
                                        <p id="stat-total" class="text-3xl md:text-4xl font-bold leading-tight">0</p>
                                        <div class="mt-4 h-1.5 w-full rounded-full bg-slate-100 overflow-hidden">
                                            <div class="h-1.5 rounded-full bg-primary" style="width: 100%"></div>
                                        </div>
                                    </div>
                                </div>
                                <div
                                    class="relative overflow-hidden rounded-2xl border border-slate-200 bg-white p-5 shadow-sm flex flex-col justify-between">
                                    <div class="flex items-start justify-between gap-3 mb-4">
                                        <div>
                                            <p class="text-[11px] uppercase tracking-[0.2em] text-slate-400">Confirmed
                                            </p>
                                            <p class="text-xs text-slate-500">Active bookings</p>
                                        </div>
                                        <div
                                            class="h-12 w-12 rounded-xl bg-orange-100 text-orange-600 flex items-center justify-center text-xl shadow-sm">
                                            🏨</div>
                                    </div>
                                    <div>
                                        <p class="text-3xl md:text-4xl font-bold text-emerald-600 leading-tight">
                                            <span id="stat-confirmed">0</span> <span
                                                class="text-[11px] text-slate-500">of <span
                                                    id="stat-confirmed-total">0</span></span>
                                        </p>
                                        <div class="mt-4 h-1.5 w-full rounded-full bg-slate-100 overflow-hidden">
                                            <div id="stat-confirmed-bar" class="h-1.5 rounded-full bg-emerald-500"
                                                style="width: 0%"></div>
                                        </div>
                                    </div>
                                </div>
                                <div
                                    class="relative overflow-hidden rounded-2xl border border-slate-200 bg-white p-5 shadow-sm flex flex-col justify-between">
                                    <div class="flex items-start justify-between gap-3 mb-4">
                                        <div>
                                            <p class="text-[11px] uppercase tracking-[0.2em] text-slate-400">
                                                Availability</p>
                                            <p class="text-xs text-slate-500">Rooms available</p>
                                        </div>
                                        <div
                                            class="h-10 w-10 rounded-xl bg-sky-500/5 flex items-center justify-center text-sky-600">
                                            <i class="fa-solid fa-bed text-sm"></i>
                                        </div>
                                    </div>
                                    <div>
                                        <p class="text-3xl md:text-4xl font-bold text-sky-600 leading-tight">
                                            <span id="stat-avail">0</span> <span class="text-[11px] text-slate-500">/
                                                <span id="stat-avail-total">0</span></span>
                                        </p>
                                        <div class="mt-4 h-1.5 w-full rounded-full bg-slate-100 overflow-hidden">
                                            <div id="stat-avail-bar" class="h-1.5 rounded-full bg-sky-500"
                                                style="width: 0%"></div>
                                        </div>
                                    </div>
                                </div>
                                <div
                                    class="relative overflow-hidden rounded-2xl border border-slate-200 bg-white p-5 shadow-sm flex flex-col justify-between">
                                    <div class="flex items-start justify-between gap-3 mb-4">
                                        <div>
                                            <p class="text-[11px] uppercase tracking-[0.2em] text-slate-400">Revenue</p>
                                            <p class="text-xs text-slate-500">From reservations</p>
                                        </div>
                                        <div
                                            class="h-10 w-10 rounded-xl bg-amber-500/5 flex items-center justify-center text-amber-500">
                                            <i class="fa-solid fa-coins text-sm"></i>
                                        </div>
                                    </div>
                                    <div>
                                        <p id="stat-revenue"
                                            class="text-3xl md:text-4xl font-bold text-amber-500 leading-tight">LKR 0
                                        </p>
                                        <div class="mt-4 h-1.5 w-full rounded-full bg-slate-100 overflow-hidden">
                                            <div class="h-1.5 rounded-full bg-amber-400" style="width: 72%"></div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- Middle stats -->
                            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                <div class="rounded-2xl border border-slate-200 bg-white p-4 text-center shadow-sm">
                                    <p class="text-[11px] uppercase tracking-[0.25em] text-slate-400">Pending</p>
                                    <p id="stat-pending" class="mt-2 text-3xl font-semibold text-amber-500">0</p>
                                    <p class="mt-1 text-[11px] text-slate-500">Awaiting confirmation</p>
                                </div>
                                <div class="rounded-2xl border border-slate-200 bg-white p-4 text-center shadow-sm">
                                    <p class="text-[11px] uppercase tracking-[0.25em] text-slate-400">Cancelled</p>
                                    <p id="stat-cancelled" class="mt-2 text-3xl font-semibold text-primary">0</p>
                                    <p class="mt-1 text-[11px] text-slate-500">Cancelled or no-show</p>
                                </div>
                            </div>

                            <!-- Recent reservations -->
                            <div class="rounded-2xl border border-slate-200 bg-white shadow-sm overflow-hidden">
                                <div
                                    class="flex flex-col md:flex-row md:items-center md:justify-between gap-3 px-5 py-4 border-b border-slate-200">
                                    <div>
                                        <h3 class="text-sm font-semibold">Recent Reservations</h3>
                                        <p class="text-[11px] text-slate-500 mt-0.5">Latest bookings</p>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/admin/reservations.jsp"
                                        class="inline-flex items-center gap-1 rounded-full border border-slate-200 bg-white px-3 py-1 text-[11px] font-medium text-slate-700 hover:border-primary hover:text-primary transition">View
                                        all →</a>
                                </div>
                                <div class="overflow-x-auto">
                                    <table class="min-w-full text-sm text-left text-slate-700">
                                        <thead
                                            class="text-[11px] uppercase tracking-wide text-slate-500 bg-slate-50 border-b border-slate-200">
                                            <tr>
                                                <th class="px-4 py-3">#ID</th>
                                                <th class="px-4 py-3">Guest</th>
                                                <th class="px-4 py-3">Room</th>
                                                <th class="px-4 py-3">Check-in</th>
                                                <th class="px-4 py-3">Check-out</th>
                                                <th class="px-4 py-3 text-right">Cost</th>
                                                <th class="px-4 py-3 text-center">Status</th>
                                            </tr>
                                        </thead>
                                        <tbody id="recent-table-body">
                                            <!-- Dynamics rows -->
                                        </tbody>
                                    </table>
                                    <div id="no-recent" class="hidden py-12 text-center text-slate-400 text-sm">No
                                        reservations yet.</div>
                                </div>
                            </div>
                        </div>
                    </main>
                </div>

                <script>
                    const API_URL = '${pageContext.request.contextPath}';
                    const SESSION_ID = '<%= session.getId() %>';

                    const fmtDate = (d) => d ? new Date(d).toLocaleDateString('en-GB') : '—';
                    const statusCls = (s) => {
                        if (s === 'confirmed') return 'bg-emerald-50 text-emerald-700 border-emerald-200';
                        if (s === 'pending') return 'bg-amber-50 text-amber-700 border-amber-200';
                        return 'bg-primary/10 text-primary border-primary/40';
                    };

                    async function loadDashboard() {
                        try {
                            const [resRes, roomRes] = await Promise.all([
                                fetch(API_URL + '/reservations/all', { headers: { 'Session-Id': SESSION_ID } }).then(r => r.json()),
                                fetch(API_URL + '/rooms/all', { headers: { 'Session-Id': SESSION_ID } }).then(r => r.json())
                            ]);

                            const reservations = resRes.reservations || resRes || [];
                            // Sort reservations by ID descending to get most recent
                            reservations.sort((a, b) => b.reservationId - a.reservationId);
                            const rooms = roomRes.rooms || roomRes || [];

                            const confirmed = reservations.filter(r => r.status === 'confirmed').length;
                            const pending = reservations.filter(r => r.status === 'pending').length;
                            const cancelled = reservations.filter(r => r.status === 'cancelled').length;
                            const revenue = reservations.reduce((s, r) => s + (Number(r.totalCost) || 0), 0);
                            const available = rooms.filter(r => r.available !== false).length;

                            const total = reservations.length;
                            const totalRooms = rooms.length;

                            // Update UI KPI
                            document.getElementById('stat-total').innerText = total;
                            document.getElementById('stat-confirmed').innerText = confirmed;
                            document.getElementById('stat-confirmed-total').innerText = total;
                            document.getElementById('stat-confirmed-bar').style.width = total ? (confirmed / total) * 100 + '%' : '0%';

                            document.getElementById('stat-avail').innerText = available;
                            document.getElementById('stat-avail-total').innerText = totalRooms;
                            document.getElementById('stat-avail-bar').style.width = totalRooms ? (available / totalRooms) * 100 + '%' : '0%';

                            document.getElementById('stat-revenue').innerText = 'LKR ' + revenue.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });

                            document.getElementById('stat-pending').innerText = pending;
                            document.getElementById('stat-cancelled').innerText = cancelled;

                            // Recent table
                            const recent = reservations.slice(0, 5);
                            const tbody = document.getElementById('recent-table-body');
                            tbody.innerHTML = '';
                            if (recent.length === 0) {
                                document.getElementById('no-recent').classList.remove('hidden');
                            } else {
                                recent.forEach(r => {
                                    const tr = document.createElement('tr');
                                    tr.className = 'border-b border-slate-100 last:border-0 hover:bg-slate-50 transition';
                                    tr.innerHTML = `
                            <td class="px-4 py-3 font-mono text-slate-400 text-xs">#`+ r.reservationId + `</td>
                            <td class="px-4 py-3 font-medium text-slate-900">`+ (r.guestName || '') + `</td>
                            <td class="px-4 py-3"><span class="bg-slate-100 px-2 py-0.5 rounded-full text-xs border border-slate-200">`+ (r.roomType || '') + `</span></td>
                            <td class="px-4 py-3 text-xs text-slate-500">`+ fmtDate(r.checkIn) + `</td>
                            <td class="px-4 py-3 text-xs text-slate-500">`+ fmtDate(r.checkOut) + `</td>
                            <td class="px-4 py-3 text-right font-semibold text-emerald-600">LKR `+ (Number(r.totalCost) || 0).toFixed(2) + `</td>
                            <td class="px-4 py-3 text-center"><span class="inline-flex items-center rounded-full px-2.5 py-0.5 text-[11px] font-semibold border `+ statusCls(r.status) + `">` + (r.status || '').toUpperCase() + `</span></td>
                        `;
                                    tbody.appendChild(tr);
                                });
                            }
                        } catch (e) {
                            console.error("Failed to load dashboard metrics", e);
                        }

                        document.getElementById('loading').classList.add('hidden');
                        document.getElementById('dashboard-content').classList.remove('hidden');
                    }

                    document.addEventListener('DOMContentLoaded', loadDashboard);
                </script>
            </body>

            </html>