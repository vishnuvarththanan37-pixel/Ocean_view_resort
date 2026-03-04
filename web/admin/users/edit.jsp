<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "users" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null || (!"ADMIN".equalsIgnoreCase(currentUser.getRole().name()) &&
            !"STAFF".equalsIgnoreCase(currentUser.getRole().name()))) { response.sendRedirect(request.getContextPath()
            + "/admin/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>Edit User - Admin - OceanView</title>
                <jsp:include page="../includes/head.jsp" />
            </head>

            <body class="min-h-screen bg-slate-50 text-slate-900 flex flex-col">
                <jsp:include page="../includes/header.jsp" />

                <div class="flex flex-1 overflow-hidden">
                    <jsp:include page="../includes/sidebar.jsp" />

                    <main class="flex-1 overflow-auto bg-slate-50 p-6">
                        <div class="max-w-2xl mx-auto">
                            <!-- Breadcrumb -->
                            <div class="flex items-center gap-2 mb-6">
                                <a href="${pageContext.request.contextPath}/admin/users.jsp"
                                    class="text-xs text-primary hover:underline">�? Users</a>
                                <span class="text-slate-300 text-xs">/</span>
                                <a id="nav-view-link" href="#" class="text-xs text-primary hover:underline">User #<span
                                        id="breadcrumb-id"></span></a>
                                <span class="text-slate-300 text-xs">/</span>
                                <span class="text-xs text-slate-500">Edit</span>
                            </div>

                            <div class="flex items-center justify-between mb-6">
                                <div>
                                    <h2 class="text-xl font-bold">Edit User</h2>
                                    <p class="text-xs text-slate-500 mt-1">Dashboard › Users › #<span
                                            id="subtitle-id"></span> › Edit</p>
                                </div>
                                <a id="btn-back-view" href="#"
                                    class="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition">
                                    �? Back to View
                                </a>
                            </div>

                            <div id="error-msg"
                                class="hidden mb-4 rounded-lg bg-red-50 border border-red-200 p-3 text-sm text-red-700">
                            </div>
                            <div id="success-msg"
                                class="hidden mb-4 rounded-lg bg-emerald-50 border border-emerald-200 p-3 text-sm text-emerald-700">
                            </div>

                            <div id="loading"
                                class="bg-white border border-slate-200 rounded-2xl p-8 text-center text-slate-500 shadow-sm">
                                Loading user details...</div>

                            <form id="edit-form"
                                class="hidden bg-white border border-slate-200 rounded-2xl p-6 shadow-sm space-y-5">
                                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Full
                                            Name *</label>
                                        <input type="text" id="name" required
                                            class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60"
                                            placeholder="Full name" />
                                    </div>
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Email
                                            Address *</label>
                                        <input type="email" id="email" required
                                            class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60"
                                            placeholder="email@example.com" />
                                    </div>
                                </div>

                                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Contact
                                            Number</label>
                                        <input type="tel" id="contactNumber"
                                            class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60"
                                            placeholder="+94 77 000 0000" />
                                    </div>
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Role</label>
                                        <select id="role"
                                            class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60">
                                            <option value="CUSTOMER">Customer</option>
                                            <option value="STAFF">Staff</option>
                                            <option value="ADMIN">Admin</option>
                                        </select>
                                    </div>
                                </div>

                                <div>
                                    <label
                                        class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Address</label>
                                    <textarea id="address" rows="3"
                                        class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60"
                                        placeholder="Full address"></textarea>
                                </div>

                                <div class="flex justify-end gap-3 pt-2">
                                    <a id="btn-cancel" href="#"
                                        class="rounded-lg border border-slate-200 bg-white px-5 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">
                                        Cancel
                                    </a>
                                    <button type="submit" id="btn-submit"
                                        class="rounded-lg bg-primary px-5 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 transition shadow">
                                        💾 Save Changes
                                    </button>
                                </div>
                            </form>
                        </div>
                    </main>
                </div>

                <script>
                    const API_URL = '${pageContext.request.contextPath}';
                    const SESSION_ID = '<%= session.getId() %>';
                    const urlParams = new URLSearchParams(window.location.search);
                    const userId = urlParams.get('id');

                    function showMessage(type, msg) {
                        const err = document.getElementById('error-msg');
                        const suc = document.getElementById('success-msg');
                        err.classList.add('hidden');
                        suc.classList.add('hidden');
                        if (type === 'error') {
                            err.innerHTML = '⚠�? ' + msg;
                            err.classList.remove('hidden');
                        } else {
                            suc.innerHTML = '✅ ' + msg;
                            suc.classList.remove('hidden');
                        }
                    }

                    async function init() {
                        if (!userId) {
                            document.getElementById('loading').innerHTML = 'No User ID provided.';
                            return;
                        }

                        document.getElementById('breadcrumb-id').innerText = userId;
                        document.getElementById('subtitle-id').innerText = userId;

                        const viewUrl = `${pageContext.request.contextPath}/admin/users/view.jsp?id=` + userId;
                        document.getElementById('nav-view-link').href = viewUrl;
                        document.getElementById('btn-back-view').href = viewUrl;
                        document.getElementById('btn-cancel').href = viewUrl;

                        try {
                            const res = await fetch(API_URL + '/auth/users/' + userId, { headers: { 'Session-Id': SESSION_ID } });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message || 'User not found');

                            const u = d.user;
                            document.getElementById('name').value = u.name || '';
                            document.getElementById('email').value = u.email || '';
                            document.getElementById('contactNumber').value = u.contactNumber || '';
                            document.getElementById('address').value = u.address || '';
                            document.getElementById('role').value = (u.role || 'CUSTOMER').toUpperCase();

                            document.getElementById('loading').classList.add('hidden');
                            document.getElementById('edit-form').classList.remove('hidden');
                        } catch (e) {
                            showMessage('error', e.message);
                            document.getElementById('loading').classList.add('hidden');
                        }
                    }

                    document.getElementById('edit-form').addEventListener('submit', async (e) => {
                        e.preventDefault();
                        showMessage('error', '');

                        const btn = document.getElementById('btn-submit');
                        btn.disabled = true;
                        btn.innerText = 'Saving...';

                        const payload = {
                            name: document.getElementById('name').value,
                            email: document.getElementById('email').value,
                            contactNumber: document.getElementById('contactNumber').value,
                            address: document.getElementById('address').value,
                            role: document.getElementById('role').value
                        };

                        try {
                            const res = await fetch(API_URL + '/auth/users/' + userId, {
                                method: 'PUT',
                                headers: { 'Content-Type': 'application/json', 'Session-Id': SESSION_ID },
                                body: JSON.stringify(payload)
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message || 'Failed to update');

                            showMessage('success', 'User updated successfully');
                            setTimeout(() => window.location.href = `${pageContext.request.contextPath}/admin/users/view.jsp?id=${userId}`, 1000);
                        } catch (ex) {
                            showMessage('error', ex.message || 'Failed to update user');
                            btn.disabled = false;
                            btn.innerText = '💾 Save Changes';
                        }
                    });

                    document.addEventListener('DOMContentLoaded', init);
                </script>
            </body>

            </html>
