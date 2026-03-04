<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "users" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null || (!"ADMIN".equalsIgnoreCase(currentUser.getRole().name()) &&
            !"STAFF".equalsIgnoreCase(currentUser.getRole().name()))) { response.sendRedirect(request.getContextPath()
            + "/admin/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>Manage Users - Admin - OceanView</title>
                <jsp:include page="includes/head.jsp" />
            </head>

            <body class="min-h-screen bg-slate-50 text-slate-900 flex flex-col">
                <jsp:include page="includes/header.jsp" />

                <div class="flex flex-1 overflow-hidden">
                    <jsp:include page="includes/sidebar.jsp" />

                    <main class="flex-1 overflow-auto bg-slate-50 p-6">
                        <div class="flex items-center justify-between mb-6">
                            <div>
                                <h2 class="text-xl font-bold">Manage Users</h2>
                                <p class="text-xs text-slate-500 mt-1">Dashboard › Users — <span
                                        id="total-users-cnt">0</span> total</p>
                            </div>
                            <button onclick="loadData()"
                                class="inline-flex items-center gap-2 rounded-lg border border-slate-200 bg-white px-4 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">
                                ↻ Refresh
                            </button>
                        </div>

                        <div id="stats-container" class="hidden grid grid-cols-2 md:grid-cols-4 gap-4 mb-6">
                            <div class="bg-white border border-slate-200 rounded-xl p-4 shadow-sm">
                                <p class="text-xs text-slate-500 mb-1">Total Users</p>
                                <p id="stat-total" class="text-2xl font-bold text-slate-900">0</p>
                            </div>
                            <div class="bg-primary/5 border border-slate-200 rounded-xl p-4 shadow-sm">
                                <p class="text-xs text-slate-500 mb-1">Admins</p>
                                <p id="stat-admins" class="text-2xl font-bold text-primary">0</p>
                            </div>
                            <div class="bg-sky-50 border border-slate-200 rounded-xl p-4 shadow-sm">
                                <p class="text-xs text-slate-500 mb-1">Customers</p>
                                <p id="stat-customers" class="text-2xl font-bold text-sky-700">0</p>
                            </div>
                            <div class="bg-red-50 border border-slate-200 rounded-xl p-4 shadow-sm">
                                <p class="text-xs text-slate-500 mb-1">Locked Accounts</p>
                                <p id="stat-locked" class="text-2xl font-bold text-red-600">0</p>
                            </div>
                        </div>

                        <div id="error-msg"
                            class="hidden mb-4 rounded-lg bg-red-50 border border-red-200 p-3 text-sm text-red-700 flex gap-2">
                        </div>
                        <div id="success-msg"
                            class="hidden mb-4 rounded-lg bg-emerald-50 border border-emerald-200 p-3 text-sm text-emerald-700 flex gap-2">
                        </div>

                        <!-- Delete Confirm Modal -->
                        <div id="delete-modal"
                            class="hidden fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
                            <div class="bg-white rounded-2xl border border-slate-200 shadow-2xl w-full max-w-md p-6">
                                <div class="flex items-center gap-3 mb-4"><span class="text-3xl">🗑?</span>
                                    <h3 class="text-base font-bold">Delete User</h3>
                                </div>
                                <p class="text-sm text-slate-600 mb-3">Permanently delete the following user?</p>
                                <div class="rounded-lg bg-slate-50 border border-slate-200 p-4 mb-4 text-sm space-y-1">
                                    <p><span class="text-xs text-slate-500">Name</span><br /><strong
                                            id="del-name"></strong></p>
                                    <p><span class="text-xs text-slate-500">Email</span><br /><strong
                                            id="del-email"></strong></p>
                                    <p><span class="text-xs text-slate-500">Contact</span><br /><strong
                                            id="del-contact"></strong></p>
                                    <p><span class="text-xs text-slate-500">Role</span><br /><strong
                                            id="del-role"></strong></p>
                                </div>
                                <p
                                    class="text-xs text-red-600 bg-red-50 border border-red-200 rounded-lg px-3 py-2 mb-5">
                                    ⚠? This action is permanent and cannot be undone.
                                </p>
                                <div class="flex gap-3">
                                    <button onclick="closeDelete()"
                                        class="flex-1 rounded-lg border border-slate-200 bg-white px-4 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">Cancel</button>
                                    <button id="btn-confirm-delete" onclick="confirmDelete()"
                                        class="flex-1 rounded-lg bg-red-600 px-4 py-2.5 text-sm font-semibold text-white hover:bg-red-700 transition">Yes,
                                        Delete</button>
                                </div>
                            </div>
                        </div>

                        <!-- Search / Filter -->
                        <div
                            class="bg-white border border-slate-200 rounded-xl p-4 mb-5 shadow-sm flex flex-wrap gap-3">
                            <input type="text" id="searchTerm" placeholder="Search by name, email, phone or ID..."
                                class="flex-1 min-w-[200px] rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-primary/60" />
                            <select id="roleFilter"
                                class="rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60">
                                <option value="all">All Roles</option>
                                <option value="admin">Admin</option>
                                <option value="staff">Staff</option>
                                <option value="customer">Customer</option>
                            </select>
                            <button onclick="resetFilter()"
                                class="rounded-lg border border-slate-200 bg-white px-4 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">↻
                                Reset</button>
                            <p class="self-center text-xs text-slate-500 w-full">Showing <span
                                    id="filtered-cnt">0</span> of <span id="total-cnt2">0</span> users</p>
                        </div>

                        <div id="loading" class="py-16 text-center text-slate-500 hidden">Loading users...</div>

                        <div id="table-container"
                            class="hidden overflow-x-auto rounded-xl border border-slate-200 bg-white">
                            <table class="min-w-full text-sm text-left text-slate-700">
                                <thead class="bg-slate-50 text-xs uppercase text-slate-500 border-b border-slate-200">
                                    <tr>
                                        <th class="px-4 py-3">#ID</th>
                                        <th class="px-4 py-3">Name</th>
                                        <th class="px-4 py-3">Email</th>
                                        <th class="px-4 py-3">Contact</th>
                                        <th class="px-4 py-3 text-center">Role</th>
                                        <th class="px-4 py-3 text-center">Status</th>
                                        <th class="px-4 py-3 text-center">Attempts</th>
                                        <th class="px-4 py-3 text-right">Actions</th>
                                    </tr>
                                </thead>
                                <tbody id="table-body">
                                    <!-- Dynamic content -->
                                </tbody>
                            </table>
                        </div>

                        <div id="no-users"
                            class="hidden py-12 text-center text-slate-500 rounded-xl border border-slate-200 bg-white">
                            <p class="text-sm font-semibold">No users match your filter.</p>
                            <button onclick="resetFilter()" class="mt-3 text-xs text-primary hover:underline">Clear
                                filters</button>
                        </div>

                    </main>
                </div>

                <script>
                    const API_URL = '${pageContext.request.contextPath}';
                    const SESSION_ID = '<%= session.getId() %>';
                    const MY_USER_ID = <%= currentUser.getUserId() %>;

                    let allUsers = [];
                    let filteredUsers = [];
                    let deleteTargetId = null;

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

                    async function loadData() {
                        document.getElementById('loading').classList.remove('hidden');
                        document.getElementById('table-container').classList.add('hidden');
                        document.getElementById('no-users').classList.add('hidden');
                        document.getElementById('stats-container').classList.add('hidden');

                        try {
                            const res = await fetch(API_URL + '/auth/users', { headers: { 'Session-Id': SESSION_ID } });
                            const d = await res.json();
                            allUsers = d.users || d || [];

                            document.getElementById('total-users-cnt').innerText = allUsers.length;
                            document.getElementById('total-cnt2').innerText = allUsers.length;

                            document.getElementById('stat-total').innerText = allUsers.length;
                            document.getElementById('stat-admins').innerText = allUsers.filter(u => u.role === 'ADMIN' || u.role === 'STAFF').length;
                            document.getElementById('stat-customers').innerText = allUsers.filter(u => u.role === 'CUSTOMER').length;
                            document.getElementById('stat-locked').innerText = allUsers.filter(u => u.accountLocked).length;

                            document.getElementById('stats-container').classList.remove('hidden');

                            applyFilters();
                        } catch (e) {
                            showMessage('error', 'Failed to load users');
                        } finally {
                            document.getElementById('loading').classList.add('hidden');
                        }
                    }

                    function applyFilters() {
                        const term = document.getElementById('searchTerm').value.toLowerCase();
                        const role = document.getElementById('roleFilter').value.toUpperCase();

                        filteredUsers = allUsers.filter(u => {
                            if (role !== 'ALL' && u.role !== role) return false;
                            if (term) {
                                return (u.name || '').toLowerCase().includes(term) ||
                                    (u.email || '').toLowerCase().includes(term) ||
                                    (u.contactNumber || '').includes(term) ||
                                    String(u.userId).includes(term);
                            }
                            return true;
                        });

                        document.getElementById('filtered-cnt').innerText = filteredUsers.length;
                        renderTable();
                    }

                    document.getElementById('searchTerm').addEventListener('input', applyFilters);
                    document.getElementById('roleFilter').addEventListener('change', applyFilters);

                    function resetFilter() {
                        document.getElementById('searchTerm').value = '';
                        document.getElementById('roleFilter').value = 'all';
                        applyFilters();
                    }

                    function getRoleCls(r) {
                        return (r === 'ADMIN' || r === 'STAFF') ? 'bg-primary/10 text-primary border-primary/30' : 'bg-sky-50 text-sky-700 border-sky-200';
                    }

                    function renderTable() {
                        if (filteredUsers.length === 0) {
                            document.getElementById('table-container').classList.add('hidden');
                            document.getElementById('no-users').classList.remove('hidden');
                            return;
                        }
                        document.getElementById('no-users').classList.add('hidden');
                        document.getElementById('table-container').classList.remove('hidden');

                        const tbody = document.getElementById('table-body');
                        tbody.innerHTML = '';

                        filteredUsers.forEach(u => {
                            const tr = document.createElement('tr');
                            tr.className = `border-b border-slate-100 last:border-0 hover:bg-slate-50 transition \${u.accountLocked ? 'bg-red-50/30' : ''}`;

                            const isMe = String(u.userId) === String(MY_USER_ID);
                            let actionsHtml = `
                    <div class="flex items-center justify-end gap-1.5 flex-wrap">
                        <a href="${pageContext.request.contextPath}/admin/users/view.jsp?id=\${u.userId}" class="rounded-lg border border-slate-200 bg-white px-2.5 py-1 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition">👁️ View</a>
                        <a href="${pageContext.request.contextPath}/admin/users/edit.jsp?id=\${u.userId}" class="rounded-lg border border-slate-200 bg-white px-2.5 py-1 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition">✏️ Edit</a>
                        <button onclick='toggleLock(\${JSON.stringify(u).replace(/'/g, "\\'")})' class="rounded-lg border px-2.5 py-1 text-xs font-semibold transition \${u.accountLocked ? 'border-emerald-200 bg-emerald-50 text-emerald-700 hover:bg-emerald-100' : 'border-amber-200 bg-amber-50 text-amber-700 hover:bg-amber-100'}">\${u.accountLocked ? '🔓 Unlock' : '🔒 Lock'}</button>
                `;

                            if ((u.failedLoginAttempts || 0) > 0) {
                                actionsHtml += `<button onclick='resetAttempts(\${JSON.stringify(u).replace(/'/g, "\\'")})' class="rounded-lg border border-sky-200 bg-sky-50 px-2.5 py-1 text-xs font-semibold text-sky-700 hover:bg-sky-100 transition">↺ Reset</button>`;
                            }
                            if (!isMe) {
                                actionsHtml += `<button onclick='openDelete(\${JSON.stringify(u).replace(/'/g, "\\'")})' class="rounded-lg border border-red-200 bg-red-50 px-2.5 py-1 text-xs font-semibold text-red-600 hover:bg-red-100 transition">🗑️ Delete</button>`;
                            }
                            actionsHtml += `</div>`;

                            tr.innerHTML = `
                    <td class="px-4 py-3 font-mono text-slate-400 text-xs">#\${u.userId}</td>
                    <td class="px-4 py-3">
                        <a href="${pageContext.request.contextPath}/admin/users/view.jsp?id=\${u.userId}" class="font-semibold text-slate-900 hover:text-primary hover:underline transition">\${u.name}</a>
                        \${isMe ? '<span class="ml-1.5 text-[10px] font-bold bg-primary/10 text-primary px-1.5 py-0.5 rounded-full">You</span>' : ''}
                    </td>
                    <td class="px-4 py-3 text-slate-600 text-xs">\${u.email}</td>
                    <td class="px-4 py-3 text-slate-600 text-xs">\${u.contactNumber || '—'}</td>
                    <td class="px-4 py-3 text-center"><span class="inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-semibold border \${getRoleCls(u.role || '')}">\${(u.role || '').toUpperCase()}</span></td>
                    <td class="px-4 py-3 text-center"><span class="inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-semibold border \${u.accountLocked ? 'bg-red-50 text-red-600 border-red-200' : 'bg-emerald-50 text-emerald-700 border-emerald-200'}">\${u.accountLocked ? '🔒 Locked' : '✅ Active'}</span></td>
                    <td class="px-4 py-3 text-center">\${(u.failedLoginAttempts || 0) > 0 ? `< span class="inline-flex items-center gap-1 rounded-full px-2 py-0.5 text-xs font-semibold bg-amber-50 text-amber-700 border border-amber-200" >⚠️ \${ u.failedLoginAttempts }</span > ` : '<span class="text-xs text-slate-400">0</span>'}</td>
                    <td class="px-4 py-3 text-right">\${actionsHtml}</td>
                `;
                            tbody.appendChild(tr);
                        });
                    }

                    window.toggleLock = async function (u) {
                        try {
                            const res = await fetch(API_URL + '/auth/users/' + u.userId + '/lock', {
                                method: 'PATCH',
                                headers: { 'Content-Type': 'application/json', 'Session-Id': SESSION_ID },
                                body: JSON.stringify({ locked: !u.accountLocked })
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message);
                            showMessage('success', `Account "\${u.name}" \${u.accountLocked ? 'unlocked' : 'locked'}`);
                            await loadData();
                            setTimeout(() => document.getElementById('success-msg').classList.add('hidden'), 3000);
                        } catch (e) {
                            showMessage('error', e.message || 'Failed to update account status');
                        }
                    };

                    window.resetAttempts = async function (u) {
                        try {
                            const res = await fetch(API_URL + '/auth/users/' + u.userId + '/reset-attempts', {
                                method: 'PATCH', headers: { 'Session-Id': SESSION_ID }
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message);
                            showMessage('success', `Login attempts reset for "\${u.name}"`);
                            await loadData();
                            setTimeout(() => document.getElementById('success-msg').classList.add('hidden'), 3000);
                        } catch (e) {
                            showMessage('error', e.message || 'Failed to reset attempts');
                        }
                    };

                    window.openDelete = function (u) {
                        deleteTargetId = u.userId;
                        document.getElementById('del-name').innerText = u.name;
                        document.getElementById('del-email').innerText = u.email;
                        document.getElementById('del-contact').innerText = u.contactNumber || '—';
                        document.getElementById('del-role').innerText = (u.role || '').toUpperCase();
                        document.getElementById('delete-modal').classList.remove('hidden');
                    };

                    window.closeDelete = function () {
                        deleteTargetId = null;
                        document.getElementById('delete-modal').classList.add('hidden');
                        document.getElementById('btn-confirm-delete').innerText = 'Yes, Delete';
                        document.getElementById('btn-confirm-delete').disabled = false;
                    };

                    window.confirmDelete = async function () {
                        if (!deleteTargetId) return;
                        const btn = document.getElementById('btn-confirm-delete');
                        btn.disabled = true;
                        btn.innerText = 'Deleting...';

                        try {
                            const res = await fetch(API_URL + '/auth/users/' + deleteTargetId, {
                                method: 'DELETE', headers: { 'Session-Id': SESSION_ID }
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message);

                            showMessage('success', 'User deleted');
                            closeDelete();
                            await loadData();
                            setTimeout(() => document.getElementById('success-msg').classList.add('hidden'), 3000);
                        } catch (e) {
                            showMessage('error', e.message || 'Failed to delete user');
                            btn.disabled = false;
                            btn.innerText = 'Yes, Delete';
                        }
                    };

                    document.addEventListener('DOMContentLoaded', loadData);
                </script>
            </body>

            </html>