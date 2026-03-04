<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "rooms" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null || (!"ADMIN".equalsIgnoreCase(currentUser.getRole().name()) &&
            !"STAFF".equalsIgnoreCase(currentUser.getRole().name()))) { response.sendRedirect(request.getContextPath()
            + "/admin/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>Manage Rooms - Admin - OceanView</title>
                <jsp:include page="includes/head.jsp" />
            </head>

            <body class="min-h-screen bg-slate-50 text-slate-900 flex flex-col">
                <jsp:include page="includes/header.jsp" />

                <div class="flex flex-1 overflow-hidden">
                    <jsp:include page="includes/sidebar.jsp" />

                    <main class="flex-1 overflow-auto bg-slate-50 p-6">
                        <div class="flex items-center justify-between mb-6">
                            <div>
                                <h2 class="text-xl font-bold">Manage Rooms</h2>
                                <p class="text-xs text-slate-500 mt-1">Dashboard › Rooms</p>
                            </div>
                            <a href="${pageContext.request.contextPath}/admin/rooms/add.jsp"
                                class="inline-flex items-center gap-2 rounded-lg bg-primary px-4 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 transition shadow">
                                + Add Room
                            </a>
                        </div>

                        <div id="error-msg"
                            class="hidden mb-4 rounded-lg bg-red-50 border border-red-200 p-3 text-sm text-red-700 flex items-center gap-2">
                        </div>
                        <div id="success-msg"
                            class="hidden mb-4 rounded-lg bg-emerald-50 border border-emerald-200 p-3 text-sm text-emerald-700 flex items-center gap-2">
                        </div>

                        <div id="status-legend" class="hidden flex flex-wrap gap-2 mb-4">
                            <span
                                class="inline-flex items-center gap-1.5 rounded-full px-3 py-1 text-xs font-semibold border bg-emerald-50 text-emerald-700 border-emerald-200">✅
                                Available</span>
                            <span
                                class="inline-flex items-center gap-1.5 rounded-full px-3 py-1 text-xs font-semibold border bg-blue-50 text-blue-700 border-blue-200">🔑
                                Reserved (today)</span>
                            <span
                                class="inline-flex items-center gap-1.5 rounded-full px-3 py-1 text-xs font-semibold border bg-amber-50 text-amber-700 border-amber-200">🔧
                                Maintenance</span>
                            <span
                                class="inline-flex items-center gap-1.5 rounded-full px-3 py-1 text-xs font-semibold border bg-slate-100 text-slate-600 border-slate-300">🚫
                                Disabled</span>
                        </div>

                        <div id="loading" class="text-xs text-slate-500 mb-3">Loading rooms...</div>

                        <div id="table-container"
                            class="hidden overflow-x-auto rounded-xl border border-slate-200 bg-white">
                            <table class="min-w-full text-sm text-left text-slate-700">
                                <thead class="bg-slate-50 text-xs uppercase text-slate-500 border-b border-slate-200">
                                    <tr>
                                        <th class="px-4 py-3">Room #</th>
                                        <th class="px-4 py-3">Type</th>
                                        <th class="px-4 py-3">Price / Night</th>
                                        <th class="px-4 py-3">Occupancy</th>
                                        <th class="px-4 py-3">Status</th>
                                        <th class="px-4 py-3">Current Guest</th>
                                        <th class="px-4 py-3 text-right">Actions</th>
                                    </tr>
                                </thead>
                                <tbody id="table-body">
                                    <!-- Dynamic content -->
                                </tbody>
                            </table>
                        </div>

                        <div id="no-rooms"
                            class="hidden py-8 text-center text-slate-500 rounded-xl border border-slate-200 bg-white mt-4 text-sm">
                            No rooms found.
                        </div>
                    </main>
                </div>

                <!-- Script Logic -->
                <script>
                    const API_URL = '${pageContext.request.contextPath}';
                    const SESSION_ID = '<%= session.getId() %>';

                    function fmtDate(d) {
                        return d ? new Date(d).toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' }) : '—';
                    }

                    function getStatusCls(s) {
                        if (s === 'AVAILABLE') return 'bg-emerald-50 text-emerald-700 border-emerald-200';
                        if (s === 'RESERVED') return 'bg-blue-50 text-blue-700 border-blue-200';
                        if (s === 'MAINTENANCE') return 'bg-amber-50 text-amber-700 border-amber-200';
                        return 'bg-slate-100 text-slate-600 border-slate-300';
                    }

                    function getStatusIcon(s) {
                        if (s === 'AVAILABLE') return '✅';
                        if (s === 'RESERVED') return '🔑';
                        if (s === 'MAINTENANCE') return '🔧';
                        return '🚫';
                    }

                    function showMessage(type, msg) {
                        const err = document.getElementById('error-msg');
                        const suc = document.getElementById('success-msg');
                        err.classList.add('hidden');
                        suc.classList.add('hidden');
                        if (type === 'error') {
                            err.innerHTML = '⚠? ' + msg;
                            err.classList.remove('hidden');
                        } else {
                            suc.innerHTML = '✅ ' + msg;
                            suc.classList.remove('hidden');
                        }
                    }

                    async function loadRooms() {
                        document.getElementById('loading').classList.remove('hidden');
                        document.getElementById('table-container').classList.add('hidden');
                        document.getElementById('no-rooms').classList.add('hidden');
                        document.getElementById('status-legend').classList.add('hidden');

                        try {
                            const hdrs = { 'Session-Id': SESSION_ID };
                            const [roomsRes, resRes] = await Promise.all([
                                fetch(API_URL + '/rooms/all', { headers: hdrs }),
                                fetch(API_URL + '/reservations/all', { headers: hdrs })
                            ]);

                            const roomsData = await roomsRes.json();
                            const resData = await resRes.json();

                            const rawRooms = Array.isArray(roomsData) ? roomsData : (roomsData.rooms || []);
                            const rawReservations = resData.reservations || [];

                            const today = new Date();
                            today.setHours(0, 0, 0, 0);

                            const activeToday = rawReservations.filter(r => {
                                if (r.status !== 'confirmed' && r.status !== 'pending') return false;
                                const ci = r.checkIn ? new Date(r.checkIn) : null;
                                const co = r.checkOut ? new Date(r.checkOut) : null;
                                if (!ci || !co) return false;
                                ci.setHours(0, 0, 0, 0);
                                co.setHours(0, 0, 0, 0);
                                return ci <= today && today < co;
                            });

                            const byRoomId = new Map();
                            activeToday.forEach(r => {
                                if (r.roomId) {
                                    byRoomId.set(Number(r.roomId), {
                                        reservationId: r.reservationId, guestName: r.guestName, checkIn: r.checkIn, checkOut: r.checkOut
                                    });
                                }
                            });

                            const typeReservations = new Map();
                            activeToday.forEach(r => {
                                if (!r.roomId && r.roomType) {
                                    const key = String(r.roomType).toLowerCase();
                                    if (!typeReservations.has(key)) typeReservations.set(key, []);
                                    typeReservations.get(key).push({
                                        reservationId: r.reservationId, guestName: r.guestName, checkIn: r.checkIn, checkOut: r.checkOut
                                    });
                                }
                            });

                            const processedRooms = rawRooms.map(r => {
                                let reservation = r.roomId ? byRoomId.get(Number(r.roomId)) : undefined;
                                if (!reservation && r.isAvailable !== false) {
                                    const typeKey = String(r.roomType || '').toLowerCase();
                                    const queue = typeReservations.get(typeKey);
                                    if (queue && queue.length > 0) {
                                        reservation = queue.shift();
                                    }
                                }

                                return {
                                    ...r,
                                    ratePerNight: Number(r.ratePerNight || 0),
                                    status: r.status || (r.isAvailable === false ? 'DISABLED' : 'AVAILABLE'),
                                    reservedBy: reservation ? reservation.reservationId : null,
                                    guestName: reservation ? reservation.guestName : null,
                                    checkIn: reservation ? reservation.checkIn : null,
                                    checkOut: reservation ? reservation.checkOut : null
                                };
                            });

                            renderRooms(processedRooms);
                        } catch (e) {
                            showMessage('error', 'Failed to load rooms');
                        } finally {
                            document.getElementById('loading').classList.add('hidden');
                        }
                    }

                    function renderRooms(rooms) {
                        if (rooms.length === 0) {
                            document.getElementById('no-rooms').classList.remove('hidden');
                            return;
                        }

                        document.getElementById('status-legend').classList.remove('hidden');
                        document.getElementById('table-container').classList.remove('hidden');

                        // Sort by Room Number or ID
                        rooms.sort((a, b) => {
                            const nA = a.roomNumber || String(a.roomId);
                            const nB = b.roomNumber || String(b.roomId);
                            return nA.localeCompare(nB, undefined, { numeric: true, sensitivity: 'base' });
                        });

                        const tbody = document.getElementById('table-body');
                        tbody.innerHTML = '';

                        window._currentRooms = rooms;

                        rooms.forEach(r => {
                            const isRsv = !!r.reservedBy;
                            const effStatus = isRsv ? 'RESERVED' : (r.status || 'AVAILABLE');
                            const tr = document.createElement('tr');
                            tr.className = `border-b border-slate-100 last:border-0 hover:bg-slate-50 transition \${isRsv ? 'bg-blue-50/30' : ''}`;

                            let guestHtml = '<span class="text-xs text-slate-400">—</span>';
                            if (isRsv) {
                                guestHtml = `
                        <div>
                            <a href="${pageContext.request.contextPath}/admin/billing.jsp?id=\${r.reservedBy}" class="font-medium text-blue-700 hover:underline text-xs">\${r.guestName || ''}</a>
                            <p class="text-[11px] text-slate-500 mt-0.5">\${fmtDate(r.checkIn)} → \${fmtDate(r.checkOut)}</p>
                        </div>
                    `;
                            }

                            let actionsHtml = `
                    <a href="${pageContext.request.contextPath}/admin/rooms/edit.jsp?id=\${r.roomId}" class="inline-block rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition">✏️ Edit</a>
                `;

                            if (isRsv) {
                                actionsHtml += `
                        <button disabled title="Cannot disable a reserved room" class="inline-block rounded-lg border px-3 py-1.5 text-xs font-semibold transition disabled:opacity-40 disabled:cursor-not-allowed border-emerald-200 bg-emerald-50 text-emerald-700 ml-1">🚫 Disable</button>
                        <button disabled title="Cannot delete a reserved room" class="inline-block rounded-lg border border-red-200 bg-red-50 px-3 py-1.5 text-xs font-semibold text-red-600 hover:bg-red-100 transition disabled:opacity-40 disabled:cursor-not-allowed ml-1">🗑?</button>
                    `;
                            } else {
                                const toggleCls = r.isAvailable !== false ? 'border-amber-200 bg-amber-50 text-amber-700' : 'border-emerald-200 bg-emerald-50 text-emerald-700';
                                const toggleLbl = r.isAvailable !== false ? '🚫 Disable' : '✅ Enable';
                                actionsHtml += `
                        <button onclick="toggleRoom(\${r.roomId})" class="inline-block rounded-lg border px-3 py-1.5 text-xs font-semibold transition \${toggleCls} ml-1">\${toggleLbl}</button>
                        <button onclick="deleteRoom(\${r.roomId})" class="inline-block rounded-lg border border-red-200 bg-red-50 px-3 py-1.5 text-xs font-semibold text-red-600 hover:bg-red-100 transition ml-1">🗑?</button>
                    `;
                            }

                            tr.innerHTML = `
                    <td class="px-4 py-3 font-mono text-slate-500 text-xs">\${r.roomNumber || r.roomId}</td>
                    <td class="px-4 py-3"><span class="inline-flex items-center gap-1.5 text-xs font-semibold bg-slate-100 px-2.5 py-1 rounded-lg text-slate-800">🛏️ \${r.roomType}</span></td>
                    <td class="px-4 py-3 font-semibold text-slate-900">LKR \${(r.ratePerNight || 0).toLocaleString()}</td>
                    <td class="px-4 py-3 text-slate-600">\${r.maxOccupancy || 2} guests</td>
                    <td class="px-4 py-3"><span class="inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-semibold border \${getStatusCls(effStatus)}">\${getStatusIcon(effStatus)} \${effStatus}</span></td>
                    <td class="px-4 py-3">\${guestHtml}</td>
                    <td class="px-4 py-3 text-right space-x-1.5">\${actionsHtml}</td>
                `;
                            tbody.appendChild(tr);
                        });
                    }

                    window.toggleRoom = async function (id) {
                        try {
                            const res = await fetch(API_URL + '/rooms/toggle/' + id, { method: 'PATCH', headers: { 'Session-Id': SESSION_ID } });
                            if (!res.ok) throw new Error();
                            loadRooms();
                        } catch (e) {
                            showMessage('error', 'Failed to update room');
                        }
                    };

                    window.deleteRoom = async function (id) {
                        if (!confirm('Delete room #' + id + '?')) return;
                        try {
                            const res = await fetch(API_URL + '/rooms/delete/' + id, { method: 'DELETE', headers: { 'Session-Id': SESSION_ID } });
                            if (!res.ok) throw new Error();
                            showMessage('success', 'Room deleted');
                            setTimeout(() => document.getElementById('success-msg').classList.add('hidden'), 3000);
                            loadRooms();
                        } catch (e) {
                            showMessage('error', 'Failed to delete room');
                        }
                    };

                    document.addEventListener('DOMContentLoaded', loadRooms);
                </script>
            </body>

            </html>