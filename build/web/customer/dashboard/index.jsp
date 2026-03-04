<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "overview" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null) { response.sendRedirect(request.getContextPath() + "/customer/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>Customer Dashboard - OceanView</title>
                <jsp:include page="includes/head.jsp" />
            </head>

            <body class="bg-slate-50 text-slate-900 flex flex-col min-h-screen">
                <jsp:include page="includes/header.jsp" />

                <main class="flex-1 w-full max-w-7xl mx-auto px-6 py-8 flex gap-8">
                    <!-- Sidebar -->
                    <jsp:include page="includes/sidebar.jsp" />

                    <!-- Content -->
                    <section class="flex-1 space-y-8">
                        <!-- Welcome -->
                        <div class="flex items-center justify-between flex-wrap gap-3">
                            <div>
                                <h2 class="text-2xl font-semibold text-slate-900 mb-1">Welcome back, <%=
                                        currentUser.getFirstName() %> 👋</h2>
                                <p class="text-xs text-slate-500">Here's a summary of your reservations at Ocean View
                                    Resort.</p>
                            </div>
                            <a href="${pageContext.request.contextPath}/customer/reservations/add.jsp"
                                class="inline-flex items-center gap-2 rounded-lg bg-primary px-4 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 transition shadow">
                                + Book a Room
                            </a>
                        </div>

                        <!-- KPI Cards -->
                        <div class="grid grid-cols-2 md:grid-cols-2 xl:grid-cols-4 gap-4">
                            <div class="bg-white border border-slate-200 rounded-2xl p-5 flex flex-col gap-2 shadow-sm">
                                <p class="text-xs text-slate-500 font-medium">Total Reservations</p>
                                <p class="text-3xl font-bold text-slate-900" id="kpi-total">…</p>
                                <p class="text-xs text-slate-400">All time</p>
                                <div class="h-1 rounded-full bg-primary/20 mt-1">
                                    <div class="h-full bg-primary rounded-full" style="width: 100%"></div>
                                </div>
                            </div>
                            <div class="bg-white border border-slate-200 rounded-2xl p-5 flex flex-col gap-2 shadow-sm">
                                <p class="text-xs text-slate-500 font-medium">Confirmed</p>
                                <p class="text-3xl font-bold text-emerald-600" id="kpi-confirmed">…</p>
                                <p class="text-xs text-slate-400">Active bookings</p>
                                <div class="h-1 rounded-full bg-emerald-100 mt-1">
                                    <div id="bar-confirmed" class="h-full bg-emerald-500 rounded-full"
                                        style="width: 0%"></div>
                                </div>
                            </div>
                            <div class="bg-white border border-slate-200 rounded-2xl p-5 flex flex-col gap-2 shadow-sm">
                                <p class="text-xs text-slate-500 font-medium">Total Spent</p>
                                <p class="text-2xl font-bold text-slate-900" id="kpi-spent">…</p>
                                <p class="text-xs text-slate-400" id="kpi-advance">Advance paid: LKR 0</p>
                                <div class="h-1 rounded-full bg-primary/20 mt-1">
                                    <div id="bar-spent" class="h-full bg-primary rounded-full" style="width: 0%"></div>
                                </div>
                            </div>
                            <div class="bg-white border border-slate-200 rounded-2xl p-5 flex flex-col gap-2 shadow-sm">
                                <p class="text-xs text-slate-500 font-medium">Balance Due</p>
                                <p class="text-2xl font-bold text-emerald-600" id="kpi-balance">…</p>
                                <p class="text-xs text-slate-400" id="kpi-balance-desc">Loading...</p>
                                <div class="h-1 rounded-full bg-amber-100 mt-1">
                                    <div id="bar-balance" class="h-full bg-amber-400 rounded-full" style="width: 0%">
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Status summary pills -->
                        <div id="status-pills" class="flex flex-wrap gap-3 hidden">
                            <span id="pill-confirmed"
                                class="inline-flex items-center gap-1.5 rounded-full border px-3 py-1 text-xs font-semibold bg-emerald-50 border-emerald-200 text-emerald-700"></span>
                            <span id="pill-pending"
                                class="inline-flex items-center gap-1.5 rounded-full border px-3 py-1 text-xs font-semibold bg-amber-50 border-amber-200 text-amber-700"></span>
                            <span id="pill-cancelled"
                                class="inline-flex items-center gap-1.5 rounded-full border px-3 py-1 text-xs font-semibold bg-slate-100 border-slate-300 text-slate-600"></span>
                        </div>

                        <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
                            <!-- Upcoming Reservations -->
                            <div class="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm flex flex-col">
                                <div class="flex items-center justify-between mb-4">
                                    <h3 class="text-sm font-semibold text-slate-900">📅 Upcoming Stays</h3>
                                    <a href="${pageContext.request.contextPath}/customer/dashboard/reservations.jsp"
                                        class="text-xs text-primary hover:underline">View all →</a>
                                </div>
                                <div id="upcoming-list" class="space-y-3 flex-1">
                                    <p class="text-xs text-slate-400 py-4 text-center">Loading…</p>
                                </div>
                            </div>

                            <!-- Recent Reservations -->
                            <div class="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm flex flex-col">
                                <div class="flex items-center justify-between mb-4">
                                    <h3 class="text-sm font-semibold text-slate-900">�? Recent Reservations</h3>
                                    <a href="${pageContext.request.contextPath}/customer/dashboard/reservations.jsp"
                                        class="text-xs text-primary hover:underline">View all →</a>
                                </div>
                                <div id="recent-list" class="space-y-3 flex-1">
                                    <p class="text-xs text-slate-400 py-4 text-center">Loading…</p>
                                </div>
                            </div>
                        </div>

                        <!-- Quick actions -->
                        <div class="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
                            <h3 class="text-sm font-semibold text-slate-900 mb-4">⚡ Quick Actions</h3>
                            <div class="flex flex-wrap gap-3">
                                <a href="${pageContext.request.contextPath}/customer/reservations/add.jsp"
                                    class="inline-flex items-center gap-2 rounded-lg bg-primary px-4 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 transition shadow">
                                    📅 New Reservation
                                </a>
                                <a href="${pageContext.request.contextPath}/customer/dashboard/reservations.jsp"
                                    class="inline-flex items-center gap-2 rounded-lg border border-slate-200 bg-white px-4 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">
                                    📋 View All Reservations
                                </a>
                                <a href="${pageContext.request.contextPath}/customer/dashboard/profile.jsp"
                                    class="inline-flex items-center gap-2 rounded-lg border border-slate-200 bg-white px-4 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">
                                    👤 My Profile
                                </a>
                            </div>
                        </div>
                    </section>
                </main>

                <script>
                    const API_URL = '${pageContext.request.contextPath}';
                    const SESSION_ID = '<%= session.getId() %>';

                    const fmt = (d) => {
                        if (!d) return '—';
                        return new Date(d).toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' });
                    };
                    const statusCls = (s) => {
                        if (s === 'confirmed') return 'bg-emerald-50 text-emerald-700 border-emerald-200';
                        if (s === 'pending') return 'bg-amber-50 text-amber-700 border-amber-200';
                        return 'bg-slate-100 text-slate-600 border-slate-200';
                    };

                    async function fetchReservations() {
                        try {
                            const res = await fetch(API_URL + '/reservations/all', {
                                headers: { 'Session-Id': SESSION_ID }
                            });
                            const data = await res.json();

                            if (data.success) {
                                renderDashboard(data.reservations || []);
                            } else {
                                renderError();
                            }
                        } catch (err) {
                            console.error(err);
                            renderError();
                        }
                    }

                    function renderDashboard(reservations) {
                        const confirmed = reservations.filter(r => r.status === 'confirmed').length;
                        const pending = reservations.filter(r => r.status === 'pending').length;
                        const cancelled = reservations.filter(r => r.status === 'cancelled').length;

                        const totalSpend = reservations.reduce((s, r) => s + (Number(r.totalCost) || 0), 0);
                        const totalAdvance = reservations.reduce((s, r) => s + (Number(r.advancePayment) || 0), 0);
                        const balanceDue = totalSpend - totalAdvance;

                        // Update KPIs
                        document.getElementById('kpi-total').innerText = reservations.length;
                        document.getElementById('kpi-confirmed').innerText = confirmed;
                        document.getElementById('kpi-spent').innerText = 'LKR ' + totalSpend.toLocaleString();
                        document.getElementById('kpi-advance').innerText = 'Advance paid: LKR ' + totalAdvance.toLocaleString();

                        const balEl = document.getElementById('kpi-balance');
                        balEl.innerText = 'LKR ' + balanceDue.toLocaleString();
                        if (balanceDue > 0) {
                            balEl.classList.replace('text-emerald-600', 'text-amber-600');
                            document.getElementById('kpi-balance-desc').innerText = 'Outstanding at check-in';
                        } else {
                            document.getElementById('kpi-balance-desc').innerText = 'All paid up ✅';
                        }

                        // Update Bars
                        if (reservations.length) document.getElementById('bar-confirmed').style.width = (confirmed / reservations.length * 100) + '%';
                        if (totalSpend) {
                            document.getElementById('bar-spent').style.width = Math.min(100, (totalAdvance / totalSpend * 100)) + '%';
                            document.getElementById('bar-balance').style.width = Math.min(100, (balanceDue / totalSpend * 100)) + '%';
                        }

                        // Status Pills
                        if (reservations.length > 0) {
                            document.getElementById('status-pills').classList.remove('hidden');
                            document.getElementById('pill-confirmed').innerText = 'Confirmed: ' + confirmed;
                            document.getElementById('pill-pending').innerText = 'Pending: ' + pending;
                            document.getElementById('pill-cancelled').innerText = 'Cancelled: ' + cancelled;
                        }

                        // Upcoming
                        const upcoming = reservations
                            .filter(r => r.status !== 'cancelled' && r.checkIn && new Date(r.checkIn) >= new Date())
                            .sort((a, b) => new Date(a.checkIn).getTime() - new Date(b.checkIn).getTime())
                            .slice(0, 5);

                        const upcomingList = document.getElementById('upcoming-list');
                        if (upcoming.length === 0) {
                            upcomingList.innerHTML = `
                    <div class="py-8 text-center text-slate-500">
                        <p class="text-sm mb-3">No upcoming stays</p>
                        <a href="${pageContext.request.contextPath}/customer/reservations/add.jsp" class="rounded-lg bg-primary px-4 py-2 text-xs font-semibold text-white hover:bg-primary/90 transition inline-block">
                            + Book a Room
                        </a>
                    </div>
                `;
                        } else {
                            upcomingList.innerHTML = upcoming.map(r => `
                    <div class="flex items-center justify-between rounded-lg border border-slate-100 bg-slate-50 px-4 py-3">
                        <div>
                            <p class="text-sm font-semibold text-slate-900">�?�? ` + (r.roomType || 'Room') + `</p>
                            <p class="text-xs text-slate-500 mt-0.5">` + fmt(r.checkIn) + ` → ` + fmt(r.checkOut) + `</p>
                        </div>
                        <div class="text-right">
                            <span class="inline-flex items-center rounded-full px-2 py-0.5 text-xs font-semibold border ` + statusCls(r.status) + `">` + r.status.toUpperCase() + `</span>
                            <p class="text-xs text-slate-500 mt-1">LKR ` + Number(r.totalCost).toLocaleString() + `</p>
                        </div>
                    </div>
                `).join('');
                        }

                        // Recent
                        const recent = reservations.slice(0, 5);
                        const recentList = document.getElementById('recent-list');

                        if (recent.length === 0) {
                            recentList.innerHTML = '<p class="text-xs text-slate-400 py-4 text-center">No reservations yet.</p>';
                        } else {
                            recentList.innerHTML = recent.map(r => `
                    <a href="${pageContext.request.contextPath}/customer/dashboard/reservations/bill.jsp?id=` + r.reservationId + `" 
                       class="flex items-center justify-between rounded-lg border border-slate-100 bg-slate-50 px-4 py-3 cursor-pointer hover:border-primary/30 hover:bg-primary/5 transition block">
                        <div>
                            <p class="text-sm font-semibold text-slate-900">#` + r.reservationId + ` · ` + (r.roomType || 'Room') + `</p>
                            <p class="text-xs text-slate-500 mt-0.5">` + fmt(r.checkIn) + ` → ` + fmt(r.checkOut) + `</p>
                        </div>
                        <div class="text-right flex flex-col items-end">
                            <p class="text-sm font-bold text-primary mb-1">LKR ` + Number(r.totalCost).toLocaleString() + `</p>
                            <span class="inline-flex items-center rounded-full px-2 py-0.5 text-[10px] font-semibold border ` + statusCls(r.status) + `">` + r.status.toUpperCase() + `</span>
                        </div>
                    </a>
                `).join('');
                        }
                    }

                    function renderError() {
                        document.getElementById('upcoming-list').innerHTML = '<p class="text-xs text-red-500 py-4 text-center">Failed to load data</p>';
                        document.getElementById('recent-list').innerHTML = '<p class="text-xs text-red-500 py-4 text-center">Failed to load data</p>';
                    }

                    document.addEventListener('DOMContentLoaded', fetchReservations);
                </script>
            </body>

            </html>
