<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "users" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null || (!"ADMIN".equalsIgnoreCase(currentUser.getRole().name()) &&
            !"STAFF".equalsIgnoreCase(currentUser.getRole().name()))) { response.sendRedirect(request.getContextPath()
            + "/admin/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>View User - Admin - OceanView</title>
                <jsp:include page="../includes/head.jsp" />
            </head>

            <body class="min-h-screen bg-slate-50 text-slate-900 flex flex-col">
                <jsp:include page="../includes/header.jsp" />

                <div class="flex flex-1 overflow-hidden">
                    <jsp:include page="../includes/sidebar.jsp" />

                    <main class="flex-1 overflow-auto bg-slate-50 p-6">
                        <div class="max-w-4xl mx-auto space-y-6">
                            <!-- Breadcrumb -->
                            <div class="flex items-center gap-2">
                                <a href="${pageContext.request.contextPath}/admin/users.jsp"
                                    class="text-xs text-primary hover:underline">â†? Back to Users</a>
                                <span class="text-slate-300 text-xs">/</span>
                                <span class="text-xs text-slate-500">User #<span id="breadcrumb-id"></span></span>
                            </div>

                            <div id="error-msg"
                                class="hidden rounded-lg bg-red-50 border border-red-200 p-3 text-sm text-red-700">
                            </div>
                            <div id="success-msg"
                                class="hidden rounded-lg bg-emerald-50 border border-emerald-200 p-3 text-sm text-emerald-700">
                            </div>

                            <div id="loading" class="flex items-center justify-center py-24 text-slate-500 text-sm">
                                Loading user details...</div>

                            <div id="user-content" class="hidden space-y-6">
                                <!-- Header card -->
                                <div class="bg-white border border-slate-200 rounded-2xl p-6 shadow-sm">
                                    <div class="flex flex-wrap items-start justify-between gap-4">
                                        <div class="flex items-center gap-4">
                                            <div id="user-avatar"
                                                class="w-16 h-16 rounded-full bg-primary/10 flex items-center justify-center text-2xl font-bold text-primary shrink-0">
                                            </div>
                                            <div>
                                                <h2 id="user-name" class="text-xl font-bold text-slate-900"></h2>
                                                <p id="user-email" class="text-sm text-slate-500"></p>
                                                <div class="flex gap-2 mt-1.5 flex-wrap">
                                                    <span id="badge-role"
                                                        class="inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-bold border"></span>
                                                    <span id="badge-status"
                                                        class="inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-bold border"></span>
                                                </div>
                                            </div>
                                        </div>
                                        <div class="flex flex-wrap gap-2" id="action-buttons">
                                            <a id="btn-edit-link" href="#"
                                                class="inline-flex items-center gap-1.5 rounded-lg bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary/90 transition shadow">
                                                âœ?ï¸? Edit User
                                            </a>
                                            <button id="btn-toggle-lock" onclick="toggleLock()"
                                                class="inline-flex items-center gap-1.5 rounded-lg border px-4 py-2 text-sm font-semibold transition">
                                            </button>
                                            <button id="btn-reset-attempts" onclick="resetAttempts()"
                                                class="hidden inline-flex items-center gap-1.5 rounded-lg border border-sky-200 bg-sky-50 px-4 py-2 text-sm font-semibold text-sky-700 hover:bg-sky-100 transition">
                                                â†º Reset Attempts
                                            </button>
                                        </div>
                                    </div>
                                </div>

                                <!-- Details + Stats -->
                                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                                    <!-- Info -->
                                    <div class="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
                                        <h3 class="text-sm font-semibold text-slate-700 uppercase tracking-widest mb-4">
                                            ðŸ‘¤ Registration Details</h3>
                                        <div class="space-y-3">
                                            <div
                                                class="flex justify-between items-start border-b border-slate-100 pb-2">
                                                <span class="text-xs text-slate-500 shrink-0">User ID</span><span
                                                    class="font-medium text-slate-900 text-right text-sm ml-4"
                                                    id="info-id"></span>
                                            </div>
                                            <div
                                                class="flex justify-between items-start border-b border-slate-100 pb-2">
                                                <span class="text-xs text-slate-500 shrink-0">Full Name</span><span
                                                    class="font-medium text-slate-900 text-right text-sm ml-4"
                                                    id="info-name"></span>
                                            </div>
                                            <div
                                                class="flex justify-between items-start border-b border-slate-100 pb-2">
                                                <span class="text-xs text-slate-500 shrink-0">Email Address</span><span
                                                    class="font-medium text-slate-900 text-right text-sm ml-4"
                                                    id="info-email"></span>
                                            </div>
                                            <div
                                                class="flex justify-between items-start border-b border-slate-100 pb-2">
                                                <span class="text-xs text-slate-500 shrink-0">Contact Number</span><span
                                                    class="font-medium text-slate-900 text-right text-sm ml-4"
                                                    id="info-contact"></span>
                                            </div>
                                            <div
                                                class="flex justify-between items-start border-b border-slate-100 pb-2">
                                                <span class="text-xs text-slate-500 shrink-0">Role</span><span
                                                    class="font-medium text-slate-900 text-right text-sm ml-4"
                                                    id="info-role"></span>
                                            </div>
                                            <div class="border-b border-slate-100 pb-2">
                                                <span class="text-xs text-slate-500">Address</span>
                                                <p class="mt-1 font-medium text-slate-900 text-sm break-words"
                                                    id="info-address"></p>
                                            </div>
                                            <div
                                                class="flex justify-between items-center border-b border-slate-100 pb-2">
                                                <span class="text-xs text-slate-500">Failed Login Attempts</span><span
                                                    id="info-attempts" class="font-semibold text-sm"></span>
                                            </div>
                                            <div class="flex justify-between items-center">
                                                <span class="text-xs text-slate-500">Account Locked</span><span
                                                    id="info-locked" class="font-semibold text-sm"></span>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- Reservation Stats -->
                                    <div class="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
                                        <h3 class="text-sm font-semibold text-slate-700 uppercase tracking-widest mb-4">
                                            ðŸ“Š Reservation Summary</h3>
                                        <div class="grid grid-cols-2 gap-4">
                                            <div class="rounded-xl border border-slate-100 bg-slate-50 p-3">
                                                <p class="text-xs text-slate-500 mb-1">Total Reservations</p>
                                                <p class="text-xl font-bold text-slate-900" id="stat-total">0</p>
                                            </div>
                                            <div class="rounded-xl border border-slate-100 bg-slate-50 p-3">
                                                <p class="text-xs text-slate-500 mb-1">Confirmed</p>
                                                <p class="text-xl font-bold text-emerald-600" id="stat-confirmed">0</p>
                                            </div>
                                            <div class="rounded-xl border border-slate-100 bg-slate-50 p-3">
                                                <p class="text-xs text-slate-500 mb-1">Cancelled</p>
                                                <p class="text-xl font-bold text-slate-500" id="stat-cancelled">0</p>
                                            </div>
                                            <div class="rounded-xl border border-slate-100 bg-slate-50 p-3">
                                                <p class="text-xs text-slate-500 mb-1">Total Spent</p>
                                                <p class="text-xl font-bold text-primary" id="stat-spent">LKR 0</p>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- History -->
                                <div class="bg-white border border-slate-200 rounded-2xl shadow-sm overflow-hidden">
                                    <div class="px-5 py-4 border-b border-slate-200 flex items-center justify-between">
                                        <h3 class="text-sm font-semibold text-slate-700 uppercase tracking-widest">ðŸ“‹
                                            Reservation History</h3>
                                        <span class="text-xs text-slate-500"><span id="res-count">0</span>
                                            records</span>
                                    </div>
                                    <div id="no-reservations" class="hidden py-12 text-center text-slate-500 text-sm">No
                                        reservations found for this user.</div>
                                    <div id="table-container" class="hidden overflow-x-auto">
                                        <table class="min-w-full text-sm text-left text-slate-700">
                                            <thead
                                                class="bg-slate-50 text-xs uppercase text-slate-500 border-b border-slate-200">
                                                <tr>
                                                    <th class="px-4 py-3">#ID</th>
                                                    <th class="px-4 py-3">Room Type</th>
                                                    <th class="px-4 py-3">Check-in</th>
                                                    <th class="px-4 py-3">Check-out</th>
                                                    <th class="px-4 py-3 text-center">Nights</th>
                                                    <th class="px-4 py-3 text-right">Total</th>
                                                    <th class="px-4 py-3 text-center">Status</th>
                                                </tr>
                                            </thead>
                                            <tbody id="table-body">
                                            </tbody>
                                        </table>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </main>
                </div>

                <script>
                    const API_URL = '${pageContext.request.contextPath}';
                    const SESSION_ID = '<%= session.getId() %>';
                    const urlParams = new URLSearchParams(window.location.search);
                    const userId = urlParams.get('id');
                    let currentUserData = null;

                    function showMessage(type, msg) {
                        const err = document.getElementById('error-msg');
                        const suc = document.getElementById('success-msg');
                        err.classList.add('hidden');
                        suc.classList.add('hidden');
                        if (type === 'error') {
                            err.innerHTML = 'âš ï¸? ' + msg;
                            err.classList.remove('hidden');
                        } else {
                            suc.innerHTML = 'âœ… ' + msg;
                            suc.classList.remove('hidden');
                        }
                    }

                    function fmtDate(d) {
                        return d ? new Date(d).toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' }) : 'â€”';
                    }

                    function countNights(ci, co) {
                        return (ci && co) ? Math.max(1, Math.round((new Date(co).getTime() - new Date(ci).getTime()) / 86400000)) : 0;
                    }

                    function getRoleCls(r) {
                        return (r === 'ADMIN' || r === 'STAFF') ? 'bg-primary/10 text-primary border-primary/30' : 'bg-sky-50 text-sky-700 border-sky-200';
                    }

                    function getStatusCls(s) {
                        if (s === 'confirmed') return 'bg-emerald-50 text-emerald-700 border-emerald-200';
                        if (s === 'pending') return 'bg-amber-50 text-amber-700 border-amber-200';
                        return 'bg-slate-100 text-slate-600 border-slate-200';
                    }

                    async function init() {
                        if (!userId) {
                            document.getElementById('loading').innerHTML = 'No User ID provided.';
                            return;
                        }
                        document.getElementById('breadcrumb-id').innerText = userId;

                        try {
                            const hdrs = { 'Session-Id': SESSION_ID };
                            const [uRes, rRes] = await Promise.all([
                                fetch(API_URL + '/auth/users/' + userId, { headers: hdrs }),
                                fetch(API_URL + '/reservations/all', { headers: hdrs })
                            ]);

                            const ud = await uRes.json();
                            if (!uRes.ok || ud.success === false) throw new Error(ud.message || 'User not found');

                            currentUserData = ud.user;

                            const rd = await rRes.json();
                            const allReservations = rd.reservations || [];
                            const userReservations = allReservations.filter(r => String(r.userId) === String(userId));

                            renderUser(currentUserData);
                            renderReservations(userReservations);
                        } catch (e) {
                            showMessage('error', e.message);
                            document.getElementById('error-msg').innerHTML += `<div class="mt-4"><a href="${pageContext.request.contextPath}/admin/users.jsp" class="rounded-lg border border-red-300 bg-white px-4 py-2 text-xs font-semibold text-red-600 hover:bg-red-50 transition">â†? Back</a></div>`;
                            document.getElementById('error-msg').classList.replace('text-sm', 'text-center');
                            document.getElementById('error-msg').classList.replace('p-3', 'p-8');
                            document.getElementById('error-msg').classList.remove('flex');
                        } finally {
                            document.getElementById('loading').classList.add('hidden');
                            if (currentUserData) document.getElementById('user-content').classList.remove('hidden');
                        }
                    }

                    function renderUser(u) {
                        document.getElementById('user-avatar').innerText = (u.name || "?").charAt(0).toUpperCase();
                        document.getElementById('user-name').innerText = u.name;
                        document.getElementById('user-email').innerText = u.email;

                        const badgeRole = document.getElementById('badge-role');
                        badgeRole.className = `inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-bold border ${getRoleCls(u.role)}`;
                        badgeRole.innerText = (u.role || '').toUpperCase();

                        const badgeStatus = document.getElementById('badge-status');
                        badgeStatus.className = `inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-bold border ${u.accountLocked ? 'bg-red-50 text-red-600 border-red-200' : 'bg-emerald-50 text-emerald-700 border-emerald-200'}`;
                        badgeStatus.innerText = u.accountLocked ? 'ðŸ”’ Locked' : 'âœ… Active';

                        document.getElementById('btn-edit-link').href = `${pageContext.request.contextPath}/admin/users/edit.jsp?id=${u.userId}`;

                        const btnTog = document.getElementById('btn-toggle-lock');
                        btnTog.className = `inline-flex items-center gap-1.5 rounded-lg border px-4 py-2 text-sm font-semibold transition ${u.accountLocked ? 'border-emerald-200 bg-emerald-50 text-emerald-700 hover:bg-emerald-100' : 'border-amber-200 bg-amber-50 text-amber-700 hover:bg-amber-100'}`;
                        btnTog.innerHTML = u.accountLocked ? 'ðŸ”“ Unlock' : 'ðŸ”’ Lock';

                        const btnRst = document.getElementById('btn-reset-attempts');
                        if ((u.failedLoginAttempts || 0) > 0) {
                            btnRst.classList.remove('hidden');
                        } else {
                            btnRst.classList.add('hidden');
                        }

                        document.getElementById('info-id').innerText = '#' + u.userId;
                        document.getElementById('info-name').innerText = u.name;
                        document.getElementById('info-email').innerText = u.email;
                        document.getElementById('info-contact').innerText = u.contactNumber || 'â€”';
                        document.getElementById('info-role').innerText = (u.role || '').toUpperCase();
                        document.getElementById('info-address').innerText = u.address || 'â€”';

                        const attrEl = document.getElementById('info-attempts');
                        attrEl.innerText = u.failedLoginAttempts || 0;
                        attrEl.className = ((u.failedLoginAttempts || 0) > 0) ? 'font-semibold text-sm text-amber-600' : 'font-semibold text-sm text-slate-500';

                        const lckEl = document.getElementById('info-locked');
                        lckEl.innerText = u.accountLocked ? 'Yes' : 'No';
                        lckEl.className = u.accountLocked ? 'font-semibold text-sm text-red-600' : 'font-semibold text-sm text-emerald-600';
                    }

                    function renderReservations(resArr) {
                        document.getElementById('res-count').innerText = resArr.length;

                        const confirmed = resArr.filter(r => r.status === 'confirmed').length;
                        const cancelled = resArr.filter(r => r.status === 'cancelled').length;
                        const totalSpend = resArr.reduce((s, r) => s + (Number(r.totalCost) || 0), 0);

                        document.getElementById('stat-total').innerText = resArr.length;
                        document.getElementById('stat-confirmed').innerText = confirmed;
                        document.getElementById('stat-cancelled').innerText = cancelled;
                        document.getElementById('stat-spent').innerText = 'LKR ' + totalSpend.toLocaleString();

                        if (resArr.length === 0) {
                            document.getElementById('no-reservations').classList.remove('hidden');
                        } else {
                            document.getElementById('table-container').classList.remove('hidden');
                            const tbody = document.getElementById('table-body');
                            tbody.innerHTML = '';
                            resArr.forEach(r => {
                                const tr = document.createElement('tr');
                                tr.className = "border-b border-slate-100 last:border-0 hover:bg-slate-50 transition";

                                tr.innerHTML = `
                        <td class="px-4 py-3 font-mono text-slate-400 text-xs">#${r.reservationId}</td>
                        <td class="px-4 py-3"><span class="bg-slate-100 px-2 py-0.5 rounded text-xs">ðŸ›?ï¸? ${r.roomType || ''}</span></td>
                        <td class="px-4 py-3 text-slate-600 text-xs">${fmtDate(r.checkIn)}</td>
                        <td class="px-4 py-3 text-slate-600 text-xs">${fmtDate(r.checkOut)}</td>
                        <td class="px-4 py-3 text-center text-slate-600">${countNights(r.checkIn, r.checkOut)}</td>
                        <td class="px-4 py-3 text-right font-semibold text-slate-900">LKR ${Number(r.totalCost).toLocaleString(undefined, { minimumFractionDigits: 2 })}</td>
                        <td class="px-4 py-3 text-center"><span class="inline-flex items-center rounded-full px-2 py-0.5 text-xs font-semibold border ${getStatusCls(r.status)}">${(r.status || '').toUpperCase()}</span></td>
                    `;
                                tbody.appendChild(tr);
                            });
                        }
                    }

                    window.toggleLock = async function () {
                        if (!currentUserData) return;
                        const btn = document.getElementById('btn-toggle-lock');
                        btn.disabled = true;
                        try {
                            const res = await fetch(API_URL + '/auth/users/' + currentUserData.userId + '/lock', {
                                method: 'PATCH',
                                headers: { 'Content-Type': 'application/json', 'Session-Id': SESSION_ID },
                                body: JSON.stringify({ locked: !currentUserData.accountLocked })
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message);
                            showMessage('success', `Account ${currentUserData.accountLocked ? 'unlocked' : 'locked'} successfully`);
                            currentUserData = d.user;
                            renderUser(currentUserData);
                            setTimeout(() => document.getElementById('success-msg').classList.add('hidden'), 3000);
                        } catch (e) {
                            showMessage('error', e.message || 'Failed to update account status');
                        } finally {
                            btn.disabled = false;
                        }
                    };

                    window.resetAttempts = async function () {
                        if (!currentUserData) return;
                        try {
                            const res = await fetch(API_URL + '/auth/users/' + currentUserData.userId + '/reset-attempts', {
                                method: 'PATCH', headers: { 'Session-Id': SESSION_ID }
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message);
                            showMessage('success', 'Failed login attempts reset');
                            currentUserData = d.user;
                            renderUser(currentUserData);
                            setTimeout(() => document.getElementById('success-msg').classList.add('hidden'), 3000);
                        } catch (e) {
                            showMessage('error', e.message || 'Failed to reset attempts');
                        }
                    };

                    document.addEventListener('DOMContentLoaded', init);
                </script>
            </body>

            </html>
