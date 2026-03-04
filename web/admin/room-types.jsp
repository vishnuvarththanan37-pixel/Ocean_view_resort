<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "room-types" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null || (!"ADMIN".equalsIgnoreCase(currentUser.getRole().name()) &&
            !"STAFF".equalsIgnoreCase(currentUser.getRole().name()))) { response.sendRedirect(request.getContextPath()
            + "/admin/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>Room Types - Admin - OceanView</title>
                <jsp:include page="includes/head.jsp" />
            </head>

            <body class="min-h-screen bg-slate-50 text-slate-900 flex flex-col">
                <jsp:include page="includes/header.jsp" />

                <div class="flex flex-1 overflow-hidden">
                    <jsp:include page="includes/sidebar.jsp" />

                    <main class="flex-1 overflow-auto bg-slate-50 p-6">
                        <div class="flex items-center justify-between mb-6">
                            <div>
                                <h2 class="text-xl font-bold">Room Types</h2>
                                <p class="text-xs text-slate-500 mt-1">Dashboard › Room Types — manage pricing &
                                    occupancy</p>
                            </div>
                            <button id="btn-open-add" onclick="openAdd()"
                                class="inline-flex items-center gap-2 rounded-lg bg-primary px-4 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 transition shadow">
                                + Add Room Type
                            </button>
                        </div>

                        <div id="error-msg"
                            class="hidden mb-4 rounded-lg bg-red-50 border border-red-200 p-3 text-sm text-red-700 flex gap-2">
                        </div>
                        <div id="success-msg"
                            class="hidden mb-4 rounded-lg bg-emerald-50 border border-emerald-200 p-3 text-sm text-emerald-700 flex gap-2">
                        </div>

                        <!-- Form -->
                        <div id="form-panel"
                            class="hidden bg-white border border-slate-200 rounded-2xl p-6 shadow-sm mb-6">
                            <h3 id="form-title" class="text-base font-bold mb-5">Add New Room Type</h3>
                            <form id="type-form" class="space-y-4">
                                <input type="hidden" id="typeId" />
                                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Type
                                            Name *</label>
                                        <input type="text" id="typeName" required
                                            placeholder="e.g. Deluxe, Family, Standard…"
                                            class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition" />
                                    </div>
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Price
                                            / Night (LKR) *</label>
                                        <input type="number" id="ratePerNight" min="1" required
                                            class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition" />
                                    </div>
                                </div>
                                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Max
                                            Occupancy (guests) *</label>
                                        <input type="number" id="maxOccupancy" min="1" required
                                            class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition" />
                                    </div>
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Description</label>
                                        <input type="text" id="description" placeholder="Brief description"
                                            class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition" />
                                    </div>
                                </div>
                                <div class="flex gap-3 pt-2">
                                    <button type="button" onclick="closeForm()"
                                        class="rounded-lg border border-slate-200 bg-white px-5 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">Cancel</button>
                                    <button type="submit" id="btn-submit"
                                        class="rounded-lg bg-primary px-5 py-2 text-sm font-semibold text-white hover:bg-primary/90 disabled:opacity-60 transition shadow">Add
                                        Room Type</button>
                                </div>
                            </form>
                        </div>

                        <!-- Table -->
                        <div id="loading" class="text-xs text-slate-500 mb-3 hidden">Loading room types…</div>

                        <div id="no-types"
                            class="hidden py-12 text-center text-slate-500 rounded-xl border border-slate-200 bg-white text-sm">
                            No room types yet. Click <strong>+ Add Room Type</strong> to create one.
                        </div>

                        <div id="table-container"
                            class="hidden overflow-x-auto rounded-xl border border-slate-200 bg-white">
                            <table class="min-w-full text-sm text-left text-slate-700">
                                <thead class="bg-slate-50 text-xs uppercase text-slate-500 border-b border-slate-200">
                                    <tr>
                                        <th class="px-4 py-3">Type Name</th>
                                        <th class="px-4 py-3">Price / Night</th>
                                        <th class="px-4 py-3">Max Occupancy</th>
                                        <th class="px-4 py-3">Description</th>
                                        <th class="px-4 py-3 text-right">Actions</th>
                                    </tr>
                                </thead>
                                <tbody id="table-body">
                                    <!-- Dynamic content -->
                                </tbody>
                            </table>
                        </div>

                    </main>
                </div>

                <script>
                    const API_URL = '${pageContext.request.contextPath}';
                    const SESSION_ID = '<%= session.getId() %>';
                    let types = [];
                    let isEdit = false;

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
                        document.getElementById('no-types').classList.add('hidden');

                        try {
                            const res = await fetch(API_URL + '/rooms/types/all');
                            const d = await res.json();
                            types = d.roomTypes || [];
                            renderTable();
                        } catch (e) {
                            showMessage('error', 'Failed to load room types');
                        } finally {
                            document.getElementById('loading').classList.add('hidden');
                        }
                    }

                    function renderTable() {
                        if (types.length === 0) {
                            document.getElementById('no-types').classList.remove('hidden');
                            return;
                        }
                        document.getElementById('table-container').classList.remove('hidden');
                        const tbody = document.getElementById('table-body');
                        tbody.innerHTML = '';

                        types.forEach(t => {
                            const tr = document.createElement('tr');
                            tr.className = "border-b border-slate-100 last:border-0 hover:bg-slate-50 transition";

                            const guestStr = t.maxOccupancy + ' guest' + (t.maxOccupancy !== 1 ? 's' : '');

                            tr.innerHTML = `
                    <td class="px-4 py-3 font-semibold text-slate-900">\${t.typeName}</td>
                    <td class="px-4 py-3 font-medium text-primary">LKR \${Number(t.ratePerNight).toLocaleString()}</td>
                    <td class="px-4 py-3 text-slate-600">\${guestStr}</td>
                    <td class="px-4 py-3 text-slate-500 text-xs max-w-xs truncate">\${t.description || '—'}</td>
                    <td class="px-4 py-3 text-right space-x-1.5">
                        <button onclick='openEdit(\${JSON.stringify(t).replace(/'/g, "\\'")})' class="rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition">✏️ Edit</button>
                        <button onclick='deleteType(\${t.id}, "\${t.typeName}")' class="rounded-lg border border-red-200 bg-red-50 px-3 py-1.5 text-xs font-semibold text-red-600 hover:bg-red-100 transition">🗑️ Delete</button>
                    </td>
                `;
                            tbody.appendChild(tr);
                        });
                    }

                    function openAdd() {
                        isEdit = false;
                        document.getElementById('btn-open-add').classList.add('hidden');
                        document.getElementById('form-panel').classList.remove('hidden');
                        document.getElementById('form-title').innerText = 'Add New Room Type';
                        document.getElementById('btn-submit').innerText = 'Add Room Type';

                        document.getElementById('typeId').value = '';
                        document.getElementById('typeName').value = '';
                        document.getElementById('ratePerNight').value = '1000';
                        document.getElementById('maxOccupancy').value = '2';
                        document.getElementById('description').value = '';

                        document.getElementById('error-msg').classList.add('hidden');
                        document.getElementById('success-msg').classList.add('hidden');
                    }

                    window.openEdit = function (t) {
                        isEdit = true;
                        document.getElementById('btn-open-add').classList.add('hidden');
                        document.getElementById('form-panel').classList.remove('hidden');
                        document.getElementById('form-title').innerText = 'Edit Room Type';
                        document.getElementById('btn-submit').innerText = 'Update';

                        document.getElementById('typeId').value = t.id;
                        document.getElementById('typeName').value = t.typeName;
                        document.getElementById('ratePerNight').value = t.ratePerNight;
                        document.getElementById('maxOccupancy').value = t.maxOccupancy;
                        document.getElementById('description').value = t.description || '';

                        document.getElementById('error-msg').classList.add('hidden');
                        document.getElementById('success-msg').classList.add('hidden');
                    };

                    function closeForm() {
                        document.getElementById('form-panel').classList.add('hidden');
                        document.getElementById('btn-open-add').classList.remove('hidden');
                    }

                    document.getElementById('type-form').addEventListener('submit', async (e) => {
                        e.preventDefault();
                        document.getElementById('error-msg').classList.add('hidden');
                        document.getElementById('success-msg').classList.add('hidden');

                        const btn = document.getElementById('btn-submit');
                        btn.disabled = true;
                        btn.innerText = 'Saving...';

                        const payload = {
                            id: document.getElementById('typeId').value || null,
                            typeName: document.getElementById('typeName').value,
                            ratePerNight: Number(document.getElementById('ratePerNight').value),
                            maxOccupancy: Number(document.getElementById('maxOccupancy').value),
                            description: document.getElementById('description').value
                        };

                        const url = isEdit ? API_URL + '/rooms/types/update/' + payload.id : API_URL + '/rooms/types/add';
                        const method = isEdit ? 'PUT' : 'POST';

                        try {
                            const res = await fetch(url, {
                                method,
                                headers: { 'Content-Type': 'application/json', 'Session-Id': SESSION_ID },
                                body: JSON.stringify(payload)
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message || 'Failed to save');

                            showMessage('success', d.message || 'Saved');
                            closeForm();
                            await loadData();
                            setTimeout(() => document.getElementById('success-msg').classList.add('hidden'), 3000);
                        } catch (ex) {
                            showMessage('error', ex.message || 'Failed to save');
                        } finally {
                            btn.disabled = false;
                            btn.innerText = isEdit ? 'Update' : 'Add Room Type';
                        }
                    });

                    window.deleteType = async function (id, name) {
                        if (!confirm('Delete room type "' + name + '"?')) return;
                        try {
                            const res = await fetch(API_URL + '/rooms/types/delete/' + id, { method: 'DELETE', headers: { 'Session-Id': SESSION_ID } });
                            if (!res.ok) throw new Error();
                            showMessage('success', 'Room type deleted');
                            await loadData();
                            setTimeout(() => document.getElementById('success-msg').classList.add('hidden'), 3000);
                        } catch (e) {
                            showMessage('error', 'Failed to delete room type');
                        }
                    };

                    document.addEventListener('DOMContentLoaded', loadData);
                </script>
            </body>

            </html>