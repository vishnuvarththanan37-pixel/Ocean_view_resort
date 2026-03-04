<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "rooms" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null || (!"ADMIN".equalsIgnoreCase(currentUser.getRole().name()) &&
            !"STAFF".equalsIgnoreCase(currentUser.getRole().name()))) { response.sendRedirect(request.getContextPath()
            + "/admin/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>Room Form - Admin - OceanView</title>
                <jsp:include page="../includes/head.jsp" />
            </head>

            <body class="min-h-screen bg-slate-50 text-slate-900 flex flex-col">
                <jsp:include page="../includes/header.jsp" />

                <div class="flex flex-1 overflow-hidden">
                    <jsp:include page="../includes/sidebar.jsp" />

                    <main class="flex-1 overflow-auto bg-slate-50 p-6">
                        <div class="max-w-3xl mx-auto">
                            <div class="flex items-center justify-between mb-6">
                                <div>
                                    <h2 id="page-title" class="text-xl font-bold">Add New Room</h2>
                                    <p id="page-subtitle" class="text-xs text-slate-500 mt-1">Dashboard › Rooms › Add
                                    </p>
                                </div>
                                <a href="${pageContext.request.contextPath}/admin/rooms.jsp"
                                    class="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition">
                                    �? Back to list
                                </a>
                            </div>

                            <div id="error-msg"
                                class="hidden mb-4 rounded-lg bg-red-50 border border-red-200 p-3 text-sm text-red-700">
                            </div>
                            <div id="success-msg"
                                class="hidden mb-4 rounded-lg bg-emerald-50 border border-emerald-200 p-3 text-sm text-emerald-700">
                            </div>

                            <div id="loading" class="text-xs text-slate-500 hidden">Loading room details...</div>

                            <form id="room-form"
                                class="bg-white rounded-2xl border border-slate-200 p-6 shadow-sm space-y-5">

                                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Room
                                            Number *</label>
                                        <input type="text" id="roomNumber" required
                                            class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition"
                                            placeholder="e.g. 101" />
                                    </div>
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Room
                                            Type *</label>
                                        <select id="roomType" required
                                            class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition">
                                            <option value="">-- Select Room Type --</option>
                                        </select>
                                    </div>
                                </div>

                                <div id="type-banner"
                                    class="hidden rounded-lg bg-primary/5 border border-primary/20 px-4 py-3 text-xs text-slate-700 flex flex-wrap gap-4">
                                    <span>💰 <strong>Price/Night:</strong> <span id="banner-price"></span></span>
                                    <span>👥 <strong>Max Occupancy:</strong> <span id="banner-occupancy"></span></span>
                                    <span id="banner-desc"></span>
                                </div>

                                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Status</label>
                                        <select id="status"
                                            class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition">
                                            <option value="AVAILABLE">Available</option>
                                            <option value="MAINTENANCE">Maintenance</option>
                                            <option value="DISABLED">Disabled</option>
                                        </select>
                                    </div>
                                </div>

                                <div>
                                    <label
                                        class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Description</label>
                                    <textarea id="description" rows="3"
                                        class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition"></textarea>
                                </div>

                                <div>
                                    <label
                                        class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Room
                                        Image</label>
                                    <input type="file" id="imageInput" accept="image/*"
                                        class="block w-full text-xs text-slate-600 file:mr-3 file:py-2 file:px-3 file:rounded-lg file:border-0 file:bg-slate-100 file:text-slate-700 hover:file:bg-slate-200 transition" />
                                    <img id="imagePreview" src="" alt="Room"
                                        class="hidden mt-2 h-32 w-full object-cover rounded-lg border border-slate-200" />
                                </div>

                                <div class="flex justify-end gap-3 pt-2">
                                    <a href="${pageContext.request.contextPath}/admin/rooms.jsp"
                                        class="rounded-lg border border-slate-200 bg-white px-4 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">Cancel</a>
                                    <button type="submit" id="btn-submit"
                                        class="rounded-lg bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary/90 disabled:opacity-60 transition shadow">
                                        Add Room
                                    </button>
                                </div>
                            </form>
                        </div>
                    </main>
                </div>

                <script>
                    const API_URL = '${pageContext.request.contextPath}';
                    const SESSION_ID = '<%= session.getId() %>';

                    let isEdit = false;
                    let roomId = null;
                    let roomTypes = [];
                    let formImageUrl = '';

                    let formRatePerNight = 0;
                    let formMaxOccupancy = 1;

                    const urlParams = new URLSearchParams(window.location.search);
                    if (urlParams.has('id')) {
                        isEdit = true;
                        roomId = urlParams.get('id');
                        document.getElementById('page-title').innerText = 'Edit Room';
                        document.getElementById('page-subtitle').innerText = 'Dashboard › Rooms › Edit';
                        document.getElementById('btn-submit').innerText = 'Update Room';
                    }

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
                        try {
                            const res = await fetch(API_URL + '/room-types/all');
                            const data = await res.json();
                            roomTypes = data.roomTypes || [];

                            const typeSelect = document.getElementById('roomType');
                            roomTypes.forEach(t => {
                                const opt = document.createElement('option');
                                opt.value = t.typeName;
                                opt.innerText = t.typeName;
                                typeSelect.appendChild(opt);
                            });

                            if (!isEdit && roomTypes.length > 0) {
                                typeSelect.value = roomTypes[0].typeName;
                                handleTypeChange();
                            }

                            if (isEdit) {
                                await loadRoomData();
                            }
                        } catch (e) {
                            showMessage('error', 'Failed to initialize page');
                        }
                    }

                    async function loadRoomData() {
                        document.getElementById('loading').classList.remove('hidden');
                        document.getElementById('room-form').classList.add('hidden');
                        try {
                            const res = await fetch(API_URL + '/rooms/' + roomId, { headers: { 'Session-Id': SESSION_ID } });
                            const data = await res.json();
                            if (!res.ok || data.success === false) throw new Error(data.message || 'Failed to load room');

                            const r = data.room || {};
                            document.getElementById('roomNumber').value = r.roomNumber || '';
                            document.getElementById('roomType').value = r.roomType || '';
                            document.getElementById('status').value = r.isAvailable === false ? 'DISABLED' : 'AVAILABLE';
                            document.getElementById('description').value = r.description || '';
                            formRatePerNight = Number(r.ratePerNight || 0);
                            formMaxOccupancy = r.maxOccupancy || 1;

                            if (r.imageUrl) {
                                formImageUrl = r.imageUrl;
                                const preview = document.getElementById('imagePreview');
                                preview.src = formImageUrl;
                                preview.classList.remove('hidden');
                            }

                            handleTypeChange(false);
                        } catch (e) {
                            showMessage('error', e.message || 'Failed to load room data');
                        } finally {
                            document.getElementById('loading').classList.add('hidden');
                            document.getElementById('room-form').classList.remove('hidden');
                        }
                    }

                    function handleTypeChange(overrideConfig = true) {
                        const val = document.getElementById('roomType').value;
                        const cfg = roomTypes.find(t => t.typeName === val);

                        if (cfg) {
                            if (overrideConfig) {
                                formRatePerNight = Number(cfg.ratePerNight);
                                formMaxOccupancy = cfg.maxOccupancy;
                                if (!document.getElementById('description').value && cfg.description) {
                                    document.getElementById('description').value = cfg.description;
                                }
                            }
                            document.getElementById('banner-price').innerText = 'LKR ' + Number(cfg.ratePerNight).toLocaleString();
                            document.getElementById('banner-occupancy').innerText = cfg.maxOccupancy + ' guest(s)';
                            document.getElementById('banner-desc').innerHTML = cfg.description ? '�? ' + cfg.description : '';
                            document.getElementById('type-banner').classList.remove('hidden');
                        } else {
                            document.getElementById('type-banner').classList.add('hidden');
                        }
                    }

                    document.getElementById('roomType').addEventListener('change', () => handleTypeChange(true));

                    document.getElementById('imageInput').addEventListener('change', function () {
                        const file = this.files[0];
                        if (!file) return;
                        const reader = new FileReader();
                        reader.onload = function (e) {
                            formImageUrl = e.target.result;
                            const preview = document.getElementById('imagePreview');
                            preview.src = formImageUrl;
                            preview.classList.remove('hidden');
                        };
                        reader.readAsDataURL(file);
                    });

                    document.getElementById('room-form').addEventListener('submit', async (e) => {
                        e.preventDefault();
                        document.getElementById('error-msg').classList.add('hidden');
                        document.getElementById('success-msg').classList.add('hidden');

                        const valType = document.getElementById('roomType').value;
                        if (!valType) {
                            showMessage('error', 'Please select a room type.');
                            return;
                        }

                        const btn = document.getElementById('btn-submit');
                        btn.disabled = true;
                        btn.innerText = 'Saving...';

                        const payload = {
                            roomNumber: document.getElementById('roomNumber').value,
                            roomType: valType,
                            ratePerNight: formRatePerNight,
                            maxOccupancy: formMaxOccupancy,
                            description: document.getElementById('description').value,
                            imageUrl: formImageUrl,
                            isAvailable: document.getElementById('status').value !== 'DISABLED'
                        };

                        const url = API_URL + '/rooms/' + (isEdit ? 'update/' + roomId : 'add');
                        const method = isEdit ? 'PUT' : 'POST';

                        try {
                            const res = await fetch(url, {
                                method,
                                headers: { 'Content-Type': 'application/json', 'Session-Id': SESSION_ID },
                                body: JSON.stringify(payload)
                            });
                            const data = await res.json();
                            if (!res.ok || data.success === false) throw new Error(data.message || 'Failed to save room');

                            showMessage('success', data.message || 'Room saved successfully');
                            setTimeout(() => window.location.href = '${pageContext.request.contextPath}/admin/rooms.jsp', 800);
                        } catch (ex) {
                            showMessage('error', ex.message || 'Failed to save room');
                            btn.disabled = false;
                            btn.innerText = isEdit ? 'Update Room' : 'Add Room';
                        }
                    });

                    document.addEventListener('DOMContentLoaded', init);
                </script>
            </body>

            </html>
