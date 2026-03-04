<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "reservations" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null || (!"ADMIN".equalsIgnoreCase(currentUser.getRole().name()) &&
            !"STAFF".equalsIgnoreCase(currentUser.getRole().name()))) { response.sendRedirect(request.getContextPath()
            + "/admin/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>Reservation Form - Admin - OceanView</title>
                <jsp:include page="../includes/head.jsp" />
                <style>
                    .custom-scrollbar::-webkit-scrollbar {
                        width: 6px;
                    }

                    .custom-scrollbar::-webkit-scrollbar-track {
                        background: transparent;
                    }

                    .custom-scrollbar::-webkit-scrollbar-thumb {
                        background-color: #cbd5e1;
                        border-radius: 10px;
                    }
                </style>
            </head>

            <body class="min-h-screen bg-slate-50 text-slate-900 flex flex-col">
                <jsp:include page="../includes/header.jsp" />

                <div class="flex flex-1 overflow-hidden">
                    <jsp:include page="../includes/sidebar.jsp" />

                    <main class="flex-1 overflow-auto custom-scrollbar p-6 bg-slate-50">
                        <div class="mb-6 flex items-center justify-between">
                            <div>
                                <h2 id="page-title" class="text-xl font-bold">New Reservation</h2>
                                <p id="page-subtitle" class="text-xs text-slate-500 mt-1">Dashboard › Reservations › Add
                                </p>
                            </div>
                            <a href="${pageContext.request.contextPath}/admin/reservations.jsp"
                                class="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition">
                                �? Back to list
                            </a>
                        </div>

                        <div id="error-msg"
                            class="hidden mb-4 rounded-lg bg-primary/5 border border-primary/20 p-3 text-sm text-primary">
                        </div>
                        <div id="success-msg"
                            class="hidden mb-4 rounded-lg bg-emerald-50 border border-emerald-200 p-3 text-sm text-emerald-700">
                        </div>

                        <div id="loading-spinner"
                            class="hidden bg-white border border-slate-200 rounded-2xl p-8 text-center text-slate-500 shadow-sm">
                            <i class="fa-solid fa-spinner fa-spin mr-2"></i> Loading...
                        </div>

                        <form id="reservation-form" class="grid grid-cols-1 xl:grid-cols-3 gap-6">
                            <!-- Left: Form Fields -->
                            <div class="xl:col-span-2 space-y-6">

                                <!-- Guest Details -->
                                <div class="bg-white border border-slate-200 rounded-2xl p-6 shadow-sm">
                                    <h3
                                        class="text-sm font-semibold text-primary uppercase tracking-widest mb-4 flex items-center gap-2">
                                        <i class="fa-solid fa-user text-xs"></i> Guest Details
                                    </h3>
                                    <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                        <div>
                                            <label
                                                class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Full
                                                Name *</label>
                                            <input type="text" id="guestName" required
                                                class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition" />
                                        </div>
                                        <div>
                                            <label
                                                class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Contact
                                                Number *</label>
                                            <input type="tel" id="contactNumber" required
                                                class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition" />
                                        </div>
                                        <div class="md:col-span-2">
                                            <label
                                                class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Address
                                                *</label>
                                            <textarea id="address" required rows="2"
                                                class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition"></textarea>
                                        </div>
                                    </div>
                                </div>

                                <!-- Dates -->
                                <div class="bg-white border border-slate-200 rounded-2xl p-6 shadow-sm">
                                    <h3
                                        class="text-sm font-semibold text-primary uppercase tracking-widest mb-4 flex items-center gap-2">
                                        <i class="fa-solid fa-calendar-days text-xs"></i> Stay Dates
                                    </h3>
                                    <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                        <div>
                                            <label
                                                class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Check-in
                                                Date *</label>
                                            <input type="date" id="checkIn" required
                                                class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition" />
                                        </div>
                                        <div>
                                            <label
                                                class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Check-out
                                                Date *</label>
                                            <input type="date" id="checkOut" required
                                                class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition" />
                                        </div>
                                    </div>
                                    <p id="nights-info" class="hidden mt-3 text-xs text-slate-500">
                                        <i class="fa-solid fa-moon mr-1"></i> <span id="nights-count">0</span> night(s)
                                        selected
                                    </p>
                                </div>

                                <!-- Room Type Selection -->
                                <div class="bg-white border border-slate-200 rounded-2xl p-6 shadow-sm">
                                    <h3
                                        class="text-sm font-semibold text-primary uppercase tracking-widest mb-4 flex items-center gap-2">
                                        <i class="fa-solid fa-bed text-xs"></i> Select Room Types
                                    </h3>
                                    <div id="room-types-container"
                                        class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3">
                                        <!-- Dynamic Room Types -->
                                    </div>
                                    <p id="room-type-warn" class="hidden mt-3 text-xs text-amber-600">
                                        <i class="fa-solid fa-triangle-exclamation mr-1"></i> Please select at least one
                                        room type
                                    </p>
                                </div>

                                <!-- Available Rooms per Type -->
                                <div id="available-rooms-section"
                                    class="hidden bg-white border border-slate-200 rounded-2xl p-6 shadow-sm">
                                    <h3
                                        class="text-sm font-semibold text-primary uppercase tracking-widest mb-4 flex items-center gap-2">
                                        <i class="fa-solid fa-door-open text-xs"></i> Select Rooms
                                        <span id="glb-selected-rooms-count"
                                            class="hidden ml-auto text-xs font-semibold bg-primary/10 text-primary rounded-full px-2.5 py-0.5">0
                                            selected</span>
                                    </h3>
                                    <div id="rooms-loading" class="hidden text-center py-6 text-slate-400 text-sm">
                                        <i class="fa-solid fa-spinner fa-spin mr-2"></i> Loading available rooms...
                                    </div>
                                    <p id="rooms-error" class="hidden text-sm text-primary mb-3"></p>
                                    <div id="available-rooms-container">
                                        <!-- Dynamically generated sections per room type -->
                                    </div>
                                    <p id="select-rooms-prompt" class="hidden mt-3 text-xs text-amber-600">
                                        <i class="fa-solid fa-triangle-exclamation mr-1"></i> Click on rooms above to
                                        select them
                                    </p>
                                </div>

                                <!-- Payment Option -->
                                <div class="bg-white border border-slate-200 rounded-2xl p-6 shadow-sm">
                                    <h3
                                        class="text-sm font-semibold text-primary uppercase tracking-widest mb-4 flex items-center gap-2">
                                        <i class="fa-solid fa-credit-card text-xs"></i> Payment
                                    </h3>
                                    <div class="flex gap-3 mb-4">
                                        <button type="button" id="btn-pay-full"
                                            class="flex-1 rounded-lg border px-4 py-3 text-sm font-semibold transition bg-primary text-white border-primary shadow">
                                            <i class="fa-solid fa-money-bill-wave mr-1.5"></i> Full Payment
                                        </button>
                                        <button type="button" id="btn-pay-adv"
                                            class="flex-1 rounded-lg border px-4 py-3 text-sm font-semibold transition bg-white text-slate-700 border-slate-300 hover:bg-slate-50">
                                            <i class="fa-solid fa-building-columns mr-1.5"></i> Advance Payment
                                        </button>
                                    </div>

                                    <div id="full-pay-info"
                                        class="rounded-lg bg-emerald-50 border border-emerald-200 p-3 text-sm text-emerald-700">
                                        <i class="fa-solid fa-circle-check mr-1"></i> Full payment of <strong
                                            id="full-pay-amt">LKR —</strong> will be collected at check-in.
                                    </div>

                                    <div id="adv-pay-form" class="hidden space-y-3">
                                        <div>
                                            <label
                                                class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Advance
                                                Amount (LKR)</label>
                                            <input type="number" id="advanceAmount" min="1"
                                                class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60 transition"
                                                placeholder="Enter advance amount" />
                                        </div>
                                        <div id="adv-summary"
                                            class="hidden rounded-lg bg-amber-50 border border-amber-200 p-3 text-sm space-y-1">
                                            <div class="flex justify-between text-amber-800">
                                                <span>Advance Paid Now</span>
                                                <strong id="adv-amt-display">LKR 0.00</strong>
                                            </div>
                                            <div
                                                class="flex justify-between text-amber-700 border-t border-amber-200 pt-1">
                                                <span>Balance Due at Check-in</span>
                                                <strong id="bal-amt-display">LKR 0.00</strong>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- Submit -->
                                <div class="flex items-center justify-between">
                                    <a href="${pageContext.request.contextPath}/admin/reservations.jsp"
                                        class="rounded-lg border border-slate-300 bg-white px-5 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">�?
                                        Back</a>
                                    <button type="submit" id="submit-btn"
                                        class="inline-flex justify-center items-center gap-2 rounded-lg bg-primary px-6 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 disabled:opacity-60 transition shadow-lg">
                                        <i class="fa-solid fa-circle-check"></i> <span id="submit-text">Create
                                            Reservation</span>
                                    </button>
                                </div>
                            </div>

                            <!-- Right: Summary Panel -->
                            <div class="space-y-5">
                                <div class="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
                                    <h3 class="text-sm font-semibold text-slate-700 uppercase tracking-widest mb-4">
                                        <i class="fa-solid fa-receipt mr-1.5 text-primary"></i> Booking Summary
                                    </h3>
                                    <div id="booking-summary-list" class="space-y-3 text-xs text-slate-500">
                                        No rooms selected yet.
                                    </div>
                                </div>

                                <div id="cost-estimate-panel"
                                    class="hidden bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
                                    <h3 class="text-sm font-semibold text-slate-700 uppercase tracking-widest mb-4">
                                        <i class="fa-solid fa-calculator mr-1.5 text-primary"></i> Cost Estimate
                                    </h3>
                                    <div class="space-y-2 text-sm">
                                        <div class="flex justify-between text-slate-500">
                                            <span>Nights</span>
                                            <span id="est-nights" class="text-slate-900 font-medium">0</span>
                                        </div>
                                        <div class="flex justify-between text-slate-500">
                                            <span>Rooms</span>
                                            <span id="est-rooms" class="text-slate-900 font-medium">0</span>
                                        </div>
                                        <div class="flex justify-between text-slate-500">
                                            <span>All Rooms / Night</span>
                                            <span id="est-rate" class="text-slate-900 font-medium">LKR 0.00</span>
                                        </div>
                                        <div class="flex justify-between text-slate-500">
                                            <span>Subtotal</span>
                                            <span id="est-subtotal" class="text-slate-900 font-medium">LKR 0.00</span>
                                        </div>
                                        <div class="flex justify-between text-slate-500">
                                            <span>Tax (10%)</span>
                                            <span id="est-tax" class="text-slate-900 font-medium">LKR 0.00</span>
                                        </div>
                                        <div class="border-t border-slate-200 pt-2 flex justify-between">
                                            <span class="font-semibold text-slate-900">Estimated Total</span>
                                            <span id="est-total" class="font-bold text-primary text-base">LKR
                                                0.00</span>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </form>
                    </main>
                </div>

                <!-- Script Logic -->
                <script>
                    const API_URL = '${pageContext.request.contextPath}';
                    const SESSION_ID = '<%= session.getId() %>';

                    let isEdit = false;
                    let resId = null;

                    let roomTypeConfigs = [];
                    let roomsByType = {}; // { "Single": [rooms] }

                    let selectedRoomTypes = [];
                    let roomCountByType = {}; // { "Single": 1 }
                    let selectedRoomIds = []; // [1, 5]

                    let paymentType = 'full';
                    let nightsCount = 0;
                    let estimatedCost = 0;
                    let totalRatePerNight = 0;

                    const urlParams = new URLSearchParams(window.location.search);
                    if (urlParams.has('id')) {
                        isEdit = true;
                        resId = urlParams.get('id');
                        document.getElementById('page-title').innerText = 'Edit Reservation';
                        document.getElementById('page-subtitle').innerText = 'Dashboard › Reservations › Edit';
                        document.getElementById('submit-text').innerText = 'Update Reservation';
                    }

                    const today = new Date().toISOString().split('T')[0];
                    document.getElementById('checkIn').min = today;

                    document.getElementById('checkIn').addEventListener('change', e => {
                        const co = document.getElementById('checkOut');
                        co.min = e.target.value || today;
                        updateNights();
                    });
                    document.getElementById('checkOut').addEventListener('change', updateNights);

                    document.getElementById('btn-pay-full').addEventListener('click', () => {
                        paymentType = 'full';
                        document.getElementById('btn-pay-full').className = "flex-1 rounded-lg border px-4 py-3 text-sm font-semibold transition bg-primary text-white border-primary shadow";
                        document.getElementById('btn-pay-adv').className = "flex-1 rounded-lg border px-4 py-3 text-sm font-semibold transition bg-white text-slate-700 border-slate-300 hover:bg-slate-50";
                        document.getElementById('full-pay-info').classList.remove('hidden');
                        document.getElementById('adv-pay-form').classList.add('hidden');
                    });

                    document.getElementById('btn-pay-adv').addEventListener('click', () => {
                        paymentType = 'advance';
                        document.getElementById('btn-pay-adv').className = "flex-1 rounded-lg border px-4 py-3 text-sm font-semibold transition bg-primary text-white border-primary shadow";
                        document.getElementById('btn-pay-full').className = "flex-1 rounded-lg border px-4 py-3 text-sm font-semibold transition bg-white text-slate-700 border-slate-300 hover:bg-slate-50";
                        document.getElementById('adv-pay-form').classList.remove('hidden');
                        document.getElementById('full-pay-info').classList.add('hidden');

                        const advEl = document.getElementById('advanceAmount');
                        if (!advEl.value && estimatedCost > 0) {
                            advEl.value = Math.round(estimatedCost * 0.3);
                        }
                        updateAdvSummary();
                    });

                    document.getElementById('advanceAmount').addEventListener('input', updateAdvSummary);

                    async function init() {
                        try {
                            // Load room type configs
                            const r = await fetch(API_URL + '/rooms/types/all');
                            const d = await r.json();
                            roomTypeConfigs = d.roomTypes || [];
                            renderRoomTypes();

                            if (isEdit) {
                                await loadExistingReservation();
                            }
                        } catch (e) {
                            showError('Failed to initialize');
                        }
                    }

                    async function loadExistingReservation() {
                        try {
                            const r = await fetch(API_URL + '/reservations/' + resId, { headers: { 'Session-Id': SESSION_ID } });
                            const data = await r.json();
                            const res = data.reservation || data;

                            document.getElementById('guestName').value = res.guestName || '';
                            document.getElementById('contactNumber').value = res.contactNumber || '';
                            document.getElementById('address').value = res.address || '';

                            if (res.checkIn) {
                                const ci = new Date(res.checkIn).toISOString().split('T')[0];
                                document.getElementById('checkIn').value = ci;
                                document.getElementById('checkOut').min = ci;
                            }
                            if (res.checkOut) {
                                document.getElementById('checkOut').value = new Date(res.checkOut).toISOString().split('T')[0];
                            }
                            updateNights();

                            if (data.rooms && Array.isArray(data.rooms) && data.rooms.length > 0) {
                                selectedRoomTypes = [...new Set(data.rooms.map(rm => rm.roomType))];
                                selectedRoomIds = data.rooms.map(rm => rm.roomId);
                                const counts = {};
                                data.rooms.forEach(rm => counts[rm.roomType] = (counts[rm.roomType] || 0) + 1);
                                roomCountByType = counts;
                            } else if (res.roomId) {
                                selectedRoomTypes = [res.roomType || ''];
                                selectedRoomIds = [res.roomId];
                                roomCountByType = { [res.roomType || '']: 1 };
                            }

                            if (res.advancePayment && Number(res.advancePayment) > 0) {
                                document.getElementById('btn-pay-adv').click();
                                document.getElementById('advanceAmount').value = res.advancePayment;
                            }

                            renderRoomTypes();
                            await fetchAvailableRooms();
                        } catch (e) {
                            showError('Failed to load existing reservation');
                        }
                    }

                    function updateNights() {
                        const ci = document.getElementById('checkIn').value;
                        const co = document.getElementById('checkOut').value;
                        nightsCount = (ci && co) ? Math.max(0, Math.round((new Date(co).getTime() - new Date(ci).getTime()) / 86400000)) : 0;

                        const nInfo = document.getElementById('nights-info');
                        if (nightsCount > 0) {
                            document.getElementById('nights-count').innerText = nightsCount;
                            nInfo.classList.remove('hidden');
                        } else {
                            nInfo.classList.add('hidden');
                        }
                        fetchAvailableRoomsIfValid();
                        calculateCost();
                    }

                    function fetchAvailableRoomsIfValid() {
                        if (selectedRoomTypes.length > 0) {
                            fetchAvailableRooms();
                        } else {
                            roomsByType = {};
                            renderAvailableRooms();
                            calculateCost();
                        }
                    }

                    async function fetchAvailableRooms() {
                        if (selectedRoomTypes.length === 0) {
                            document.getElementById('available-rooms-section').classList.add('hidden');
                            return;
                        }

                        document.getElementById('available-rooms-section').classList.remove('hidden');
                        document.getElementById('rooms-loading').classList.remove('hidden');
                        document.getElementById('available-rooms-container').innerHTML = '';
                        document.getElementById('rooms-error').classList.add('hidden');

                        const ci = document.getElementById('checkIn').value;
                        const co = document.getElementById('checkOut').value;
                        const dateParams = (ci && co) ? '?checkIn=' + ci + '&checkOut=' + co + '&roomType=' : '?roomType=';

                        try {
                            let newRoomsByType = {};
                            await Promise.all(selectedRoomTypes.map(async rt => {
                                const res = await fetch(API_URL + '/rooms/available' + dateParams + encodeURIComponent(rt));
                                const data = await res.json();
                                newRoomsByType[rt] = (data.rooms || []).map(r => ({
                                    roomId: r.roomId,
                                    roomNumber: r.roomNumber,
                                    roomType: r.roomType,
                                    isAvailable: r.isAvailable,
                                    ratePerNight: Number(r.ratePerNight)
                                }));
                            }));
                            roomsByType = newRoomsByType;

                            // Auto reset/apply counts
                            selectedRoomTypes.forEach(t => {
                                const count = roomCountByType[t] || 0;
                                if (count > 0) applyRoomCount(t, count, false);
                            });

                            renderRoomTypes();
                            renderAvailableRooms();
                            calculateCost();
                        } catch (e) {
                            const errEl = document.getElementById('rooms-error');
                            errEl.innerText = 'Failed to load available rooms';
                            errEl.classList.remove('hidden');
                        } finally {
                            document.getElementById('rooms-loading').classList.add('hidden');
                        }
                    }

                    function renderRoomTypes() {
                        const container = document.getElementById('room-types-container');
                        container.innerHTML = '';

                        roomTypeConfigs.forEach(t => {
                            const isSelected = selectedRoomTypes.includes(t.typeName);
                            const availCount = (roomsByType[t.typeName] || []).length;
                            const desiredCount = roomCountByType[t.typeName] || 0;
                            const actualSelected = selectedCountByType(t.typeName);

                            const borderCls = isSelected ? 'border-primary bg-primary/5 shadow-md' : 'border-slate-200 bg-white hover:border-slate-300 hover:shadow-sm';

                            const card = document.createElement('div');
                            card.className = "relative rounded-xl border-2 p-4 text-left transition-all " + borderCls;

                            let html = `
                    <div class="flex items-start gap-2 mb-2">
                        <input type="checkbox" \${isSelected ? 'checked' : ''} onclick="toggleRoomType('\${t.typeName}')" class="mt-0.5 rounded border-slate-300 text-primary cursor-pointer" />
                        <div class="flex-1">
                            <p class="font-bold text-sm text-slate-900">\${t.typeName}</p>
                            <p class="text-primary font-semibold text-xs">LKR \${Number(t.ratePerNight).toLocaleString()} / night</p>
                        </div>
                    </div>
                    <p class="text-[11px] text-slate-500 mb-1"><i class="fa-solid fa-users mr-1"></i> Max \${t.maxOccupancy} guest(s)</p>
                `;
                            if (t.description) html += `<p class="text-[10px] text-slate-400 mb-2 line-clamp-2">\${t.description}</p>`;

                            if (isSelected) {
                                html += `
                        <div class="mt-2 pt-2 border-t border-slate-200">
                            <label class="flex items-center gap-2">
                                <span class="text-[11px] text-slate-500 font-semibold whitespace-nowrap">How many rooms?</span>
                                <input type="number" min="0" max="\${availCount}" value="\${desiredCount}" onchange="applyRoomCount('\${t.typeName}', Number(this.value), true)" class="w-16 rounded-lg border border-slate-300 bg-white px-2 py-1 text-sm text-center focus:outline-none focus:ring-2 focus:ring-primary/60" />
                            </label>
                            ` + (actualSelected > 0 ? '<span class="mt-1.5 inline-flex items-center gap-1 rounded-full bg-primary/10 text-primary px-2 py-0.5 text-[10px] font-bold"><i class="fa-solid fa-bed text-[9px]"></i> ' + actualSelected + ' room(s) assigned</span>' : '') + `
                        </div>
                    `;
                            }

                            card.innerHTML = html;
                            container.appendChild(card);
                        });
                    }

                    window.toggleRoomType = function (typeName) {
                        if (selectedRoomTypes.includes(typeName)) {
                            selectedRoomTypes = selectedRoomTypes.filter(t => t !== typeName);
                            delete roomCountByType[typeName];
                            const typeRoomIds = new Set((roomsByType[typeName] || []).map(r => r.roomId));
                            selectedRoomIds = selectedRoomIds.filter(id => !typeRoomIds.has(id));
                        } else {
                            selectedRoomTypes.push(typeName);
                            roomCountByType[typeName] = 1;
                        }
                        renderRoomTypes();
                        fetchAvailableRoomsIfValid();
                    };

                    window.applyRoomCount = function (typeName, count, reRender) {
                        const rooms = roomsByType[typeName] || [];
                        const maxCount = Math.max(0, Math.min(count, rooms.length));
                        roomCountByType[typeName] = maxCount;

                        const otherTypeRoomIds = new Set((roomsByType[typeName] || []).map(r => r.roomId));
                        const otherSelected = selectedRoomIds.filter(id => !otherTypeRoomIds.has(id));

                        const autoPickedIds = rooms.slice(0, maxCount).map(r => r.roomId);
                        selectedRoomIds = [...otherSelected, ...autoPickedIds];

                        if (reRender) {
                            renderRoomTypes();
                            renderAvailableRooms();
                            calculateCost();
                        }
                    };

                    window.toggleRoom = function (roomId, typeName) {
                        if (selectedRoomIds.includes(roomId)) {
                            selectedRoomIds = selectedRoomIds.filter(id => id !== roomId);
                        } else {
                            selectedRoomIds.push(roomId);
                        }
                        const typeRooms = roomsByType[typeName] || [];
                        const typeSelCount = selectedRoomIds.filter(id => typeRooms.some(r => r.roomId === id)).length;
                        roomCountByType[typeName] = typeSelCount;

                        renderRoomTypes();
                        renderAvailableRooms();
                        calculateCost();
                    };

                    function selectedCountByType(typeName) {
                        return selectedRoomIds.filter(rid => (roomsByType[typeName] || []).some(r => r.roomId === rid)).length;
                    }

                    function renderAvailableRooms() {
                        const container = document.getElementById('available-rooms-container');
                        container.innerHTML = '';

                        document.getElementById('select-rooms-prompt').classList.toggle('hidden', selectedRoomIds.length > 0);

                        const glbCount = document.getElementById('glb-selected-rooms-count');
                        if (selectedRoomIds.length > 0) {
                            glbCount.innerText = selectedRoomIds.length + ' selected';
                            glbCount.classList.remove('hidden');
                        } else {
                            glbCount.classList.add('hidden');
                        }

                        selectedRoomTypes.forEach(typeName => {
                            const rooms = roomsByType[typeName] || [];
                            const cfg = roomTypeConfigs.find(t => t.typeName === typeName);
                            const count = selectedCountByType(typeName);

                            const section = document.createElement('div');
                            section.className = 'mb-5 last:mb-0';

                            let headerHtml = `
                    <div class="flex items-center justify-between mb-3">
                        <div class="flex items-center gap-2">
                            <span class="inline-flex items-center rounded-lg bg-slate-100 px-2.5 py-1 text-xs font-bold text-slate-700">\${typeName}</span>
                            <span class="text-[11px] text-slate-500">LKR \${cfg ? Number(cfg.ratePerNight).toLocaleString() : '—'} / night</span>
                        </div>
                        <span class="text-[11px] text-slate-500">\${count} of \${rooms.length} selected</span>
                    </div>
                `;

                            if (rooms.length === 0) {
                                headerHtml += `<div class="rounded-lg border border-dashed border-slate-300 bg-slate-50 p-4 text-center text-xs text-slate-500"><i class="fa-solid fa-circle-xmark mr-1 text-slate-400"></i> No available rooms</div>`;
                                section.innerHTML = headerHtml;
                                container.appendChild(section);
                                return;
                            }

                            const grid = document.createElement('div');
                            grid.className = 'grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-2';

                            rooms.forEach(room => {
                                const isSel = selectedRoomIds.includes(room.roomId);
                                const btn = document.createElement('button');
                                btn.type = 'button';
                                btn.className = `relative rounded-lg border-2 p-3 text-center transition-all \${isSel ? 'border-primary bg-primary/5 shadow' : 'border-slate-200 bg-white hover:border-slate-300'}`;
                                btn.onclick = () => toggleRoom(room.roomId, typeName);

                                btn.innerHTML =
                                    (isSel ? '<span class="absolute top-1.5 right-1.5 h-4 w-4 rounded-full bg-primary flex items-center justify-center"><i class="fa-solid fa-check text-white text-[8px]"></i></span>' : '') + `
                        <i class="fa-solid fa-bed text-lg mb-1 \${isSel ? 'text-primary' : 'text-slate-400'}"></i>
                        <p class="font-bold text-sm text-slate-900">\${room.roomNumber || '#' + room.roomId}</p>
                        <p class="text-[10px] text-slate-500 mt-0.5">LKR \${(room.ratePerNight || 0).toLocaleString()}</p>
                    `;
                                grid.appendChild(btn);
                            });

                            section.innerHTML = headerHtml;
                            section.appendChild(grid);
                            container.appendChild(section);
                        });
                    }

                    function calculateCost() {
                        const allAvail = Object.values(roomsByType).flat();
                        const selRooms = allAvail.filter(r => selectedRoomIds.includes(r.roomId));
                        totalRatePerNight = selRooms.reduce((s, r) => s + (r.ratePerNight || 0), 0);
                        estimatedCost = nightsCount * totalRatePerNight * 1.10;

                        document.getElementById('full-pay-amt').innerText = estimatedCost > 0 ? 'LKR ' + estimatedCost.toLocaleString(undefined, { minimumFractionDigits: 2 }) : '—';
                        document.getElementById('advanceAmount').max = estimatedCost || '';
                        updateAdvSummary();

                        const sumList = document.getElementById('booking-summary-list');
                        if (selectedRoomIds.length === 0) {
                            sumList.innerHTML = 'No rooms selected yet.';
                        } else {
                            sumList.innerHTML = '';
                            selectedRoomTypes.filter(t => selectedCountByType(t) > 0).forEach(typeName => {
                                const rList = (roomsByType[typeName] || []).filter(r => selectedRoomIds.includes(r.roomId));
                                const typeRate = rList.reduce((s, r) => s + (r.ratePerNight || 0), 0);

                                let itemsHtml = rList.map(r => `
                        <div class="flex items-center justify-between text-xs">
                            <span class="text-slate-600"><i class="fa-solid fa-bed mr-1 text-slate-400 text-[10px]"></i> \${r.roomNumber || '#' + r.roomId}</span>
                            <span class="text-slate-700 font-medium">LKR \${(r.ratePerNight || 0).toLocaleString()}</span>
                        </div>
                    `).join('');

                                const div = document.createElement('div');
                                div.className = 'rounded-lg border border-slate-200 p-3 mb-3';
                                div.innerHTML = `
                        <div class="flex items-center justify-between mb-2">
                            <span class="text-xs font-bold text-slate-700 uppercase">\${typeName}</span>
                            <span class="text-[11px] bg-primary/10 text-primary font-bold rounded-full px-2 py-0.5">\${rList.length} room(s)</span>
                        </div>
                        <div class="space-y-1">\${itemsHtml}</div>
                        <div class="border-t border-slate-200 mt-2 pt-1.5 flex justify-between text-xs">
                            <span class="text-slate-500">Subtotal / night</span>
                            <span class="font-semibold text-slate-900">LKR \${typeRate.toLocaleString()}</span>
                        </div>
                    `;
                                sumList.appendChild(div);
                            });
                        }

                        const costPanel = document.getElementById('cost-estimate-panel');
                        if (nightsCount > 0 && totalRatePerNight > 0) {
                            costPanel.classList.remove('hidden');
                            document.getElementById('est-nights').innerText = nightsCount;
                            document.getElementById('est-rooms').innerText = selectedRoomIds.length;
                            document.getElementById('est-rate').innerText = 'LKR ' + totalRatePerNight.toLocaleString(undefined, { minimumFractionDigits: 2 });
                            document.getElementById('est-subtotal').innerText = 'LKR ' + (nightsCount * totalRatePerNight).toLocaleString(undefined, { minimumFractionDigits: 2 });
                            document.getElementById('est-tax').innerText = 'LKR ' + (nightsCount * totalRatePerNight * 0.1).toLocaleString(undefined, { minimumFractionDigits: 2 });
                            document.getElementById('est-total').innerText = 'LKR ' + estimatedCost.toLocaleString(undefined, { minimumFractionDigits: 2 });
                        } else {
                            costPanel.classList.add('hidden');
                        }
                    }

                    function updateAdvSummary() {
                        const amtStr = document.getElementById('advanceAmount').value;
                        const amt = Number(amtStr) || 0;
                        const summary = document.getElementById('adv-summary');
                        if (estimatedCost > 0 && amt > 0) {
                            summary.classList.remove('hidden');
                            document.getElementById('adv-amt-display').innerText = 'LKR ' + amt.toLocaleString(undefined, { minimumFractionDigits: 2 });
                            document.getElementById('bal-amt-display').innerText = 'LKR ' + Math.max(0, estimatedCost - amt).toLocaleString(undefined, { minimumFractionDigits: 2 });
                        } else {
                            summary.classList.add('hidden');
                        }
                    }

                    function showMessage(type, msg) {
                        const err = document.getElementById('error-msg');
                        const suc = document.getElementById('success-msg');
                        err.classList.add('hidden');
                        suc.classList.add('hidden');
                        if (type === 'error') {
                            err.innerHTML = '⚠�? ' + msg;
                            err.classList.remove('hidden');
                        } else if (type === 'success') {
                            suc.innerHTML = '✅ ' + msg;
                            suc.classList.remove('hidden');
                        }
                        window.scrollTo({ top: 0, behavior: 'smooth' });
                    }
                    function showError(msg) { showMessage('error', msg); }

                    document.getElementById('reservation-form').addEventListener('submit', async (e) => {
                        e.preventDefault();
                        document.getElementById('error-msg').classList.add('hidden');
                        document.getElementById('success-msg').classList.add('hidden');

                        if (selectedRoomTypes.length === 0) {
                            showError('Please select at least one room type');
                            return;
                        }
                        if (selectedRoomIds.length === 0) {
                            showError('Please select at least one room');
                            return;
                        }

                        const btn = document.getElementById('submit-btn');
                        const txt = document.getElementById('submit-text');
                        btn.disabled = true;
                        btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> <span>Saving...</span>';

                        const payload = {
                            guestName: document.getElementById('guestName').value,
                            contactNumber: document.getElementById('contactNumber').value,
                            address: document.getElementById('address').value,
                            roomType: selectedRoomTypes[0], // primary room type
                            checkIn: document.getElementById('checkIn').value,
                            checkOut: document.getElementById('checkOut').value,
                            advancePayment: paymentType === 'full' ? null : Number(document.getElementById('advanceAmount').value),
                            roomIds: selectedRoomIds,
                            roomId: selectedRoomIds[0] // fallback primary room id
                        };

                        const url = API_URL + '/reservations/' + (isEdit ? 'update/' + resId : 'add');
                        const method = isEdit ? 'PUT' : 'POST';

                        try {
                            const res = await fetch(url, {
                                method,
                                headers: { 'Content-Type': 'application/json', 'Session-Id': SESSION_ID },
                                body: JSON.stringify(payload)
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message || 'Failed to save');

                            showMessage('success', isEdit ? 'Reservation updated successfully!' : 'Reservation created successfully!');
                            setTimeout(() => window.location.href = '${pageContext.request.contextPath}/admin/reservations.jsp', 1200);
                        } catch (ex) {
                            showError(ex.message || 'Failed to save reservation');
                            btn.disabled = false;
                            btn.innerHTML = `<i class="fa-solid \${isEdit ? 'fa-floppy-disk' : 'fa-circle-check'}"></i> <span>\${isEdit ? 'Update Reservation' : 'Create Reservation'}</span>`;
                        }
                    });

                    document.addEventListener('DOMContentLoaded', init);
                </script>
            </body>

            </html>