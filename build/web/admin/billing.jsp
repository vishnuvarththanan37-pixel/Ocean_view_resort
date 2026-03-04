<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "reservations" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null || (!"ADMIN".equalsIgnoreCase(currentUser.getRole().name()) &&
            !"STAFF".equalsIgnoreCase(currentUser.getRole().name()))) { response.sendRedirect(request.getContextPath()
            + "/admin/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>Bill / Invoice - Admin - OceanView</title>
                <jsp:include page="includes/head.jsp" />
                <style>
                    @media print {
                        body {
                            background: white !important;
                        }

                        .print\:hidden {
                            display: none !important;
                        }

                        .print\:max-w-none {
                            max-width: none !important;
                        }

                        .print\:shadow-none {
                            box-shadow: none !important;
                        }

                        .print\:border-black {
                            border-color: black !important;
                            border-width: 1px !important;
                        }

                        aside,
                        header {
                            display: none !important;
                        }

                        main {
                            padding: 0 !important;
                            margin: 0 !important;
                        }
                    }
                </style>
            </head>

            <body class="min-h-screen bg-slate-50 text-slate-900 flex flex-col">
                <div class="print:hidden">
                    <jsp:include page="includes/header.jsp" />
                </div>

                <div class="flex flex-1 overflow-hidden">
                    <div class="print:hidden h-full flex flex-col">
                        <jsp:include page="includes/sidebar.jsp" />
                    </div>

                    <main class="flex-1 overflow-auto bg-slate-50 p-6 print:bg-white print:p-0">
                        <!-- Page header -->
                        <div class="flex items-center justify-between mb-6 print:hidden">
                            <div>
                                <h2 class="text-xl font-bold">Invoice / Bill</h2>
                                <p class="text-xs text-slate-500 mt-1">
                                    Dashboard › Reservations ›
                                    <a href="${pageContext.request.contextPath}/admin/reservations.jsp"
                                        class="text-primary hover:underline ml-1">All</a>
                                    <span class="mx-1">›</span>
                                    Bill #<span id="breadcrumb-id"></span>
                                </p>
                            </div>
                            <div class="flex gap-2">
                                <a href="${pageContext.request.contextPath}/admin/reservations.jsp"
                                    class="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-4 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">
                                    ? Back
                                </a>
                                <button onclick="window.print()"
                                    class="inline-flex items-center gap-1.5 rounded-lg bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary/90 transition shadow">
                                    🖨? Print / Save PDF
                                </button>
                            </div>
                        </div>

                        <div id="loading"
                            class="flex flex-col items-center justify-center py-24 text-slate-500 text-sm gap-3 print:hidden">
                            <span class="text-4xl animate-spin">?</span>
                            <p>Generating invoice...</p>
                        </div>

                        <div id="error-container"
                            class="hidden max-w-xl mx-auto mt-12 rounded-2xl border border-red-200 bg-red-50 p-8 text-center print:hidden">
                            <p id="error-msg" class="text-red-600 font-semibold mb-4">⚠? Bill not found</p>
                            <a href="${pageContext.request.contextPath}/admin/reservations.jsp"
                                class="rounded-lg border border-red-300 bg-white px-4 py-2 text-sm font-semibold text-red-600 hover:bg-red-50 transition">
                                ? Back to Reservations
                            </a>
                        </div>

                        <div id="bill-container" class="hidden">
                            <!-- Invoice Card styled like classic hotel folio -->
                            <div class="max-w-3xl mx-auto print:max-w-none text-[11px] text-slate-800">
                                <div
                                    class="bg-white border border-slate-300 rounded-sm shadow-sm overflow-hidden print:shadow-none print:border-black">
                                    <!-- Top header with logo and hotel details -->
                                    <div class="px-8 pt-8 pb-4">
                                        <div class="flex items-start justify-between">
                                            <div>
                                                <div
                                                    class="text-[22px] font-extrabold leading-tight tracking-[0.35em] text-primary">
                                                    <div>OCEAN</div>
                                                    <div>VIEW</div>
                                                </div>
                                                <p class="mt-4 leading-4 text-[10px]">
                                                    Ocean View Resort<br />
                                                    123 Beachside Road<br />
                                                    Colombo, Sri Lanka
                                                </p>
                                            </div>
                                            <div class="text-right leading-4 text-[10px]">
                                                <p>Ocean View Resort</p>
                                                <p>123 Beachside Road</p>
                                                <p>Colombo, Sri Lanka</p>
                                                <p>Phone: +94 11 234 5678</p>
                                                <p>Email: billing@oceanview.com</p>
                                            </div>
                                        </div>
                                        <p class="mt-6 text-[10px] font-semibold tracking-[0.3em]">
                                            INFORMATION INVOICE
                                        </p>
                                    </div>

                                    <!-- Guest & reservation summary -->
                                    <div class="border-t border-slate-300"></div>
                                    <div class="px-8 py-4 leading-5">
                                        <div class="flex flex-col md:flex-row md:justify-between md:items-start gap-6">
                                            <div>
                                                <p class="text-[10px] font-semibold mb-1">Guest Address</p>
                                                <p id="inv-guest"></p>
                                                <p id="inv-address"></p>
                                                <p id="inv-contact"></p>
                                                <p>Sri Lanka</p>
                                            </div>
                                            <div class="text-[10px] min-w-[180px]">
                                                <div class="flex justify-between">
                                                    <span>Rooms</span><span id="inv-rooms"></span>
                                                </div>
                                                <div class="flex justify-between">
                                                    <span>Folio No</span><span id="inv-folio"></span>
                                                </div>
                                                <div class="flex justify-between">
                                                    <span>Arrival</span><span id="inv-checkin"></span>
                                                </div>
                                                <div class="flex justify-between">
                                                    <span>Departure</span><span id="inv-checkout"></span>
                                                </div>
                                                <div class="flex justify-between">
                                                    <span>Page No</span><span>1 of 1</span>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- Line items table -->
                                    <div class="border-t border-slate-300"></div>
                                    <div class="px-8 pb-6 pt-3">
                                        <table class="w-full border-t border-b border-slate-300 border-collapse">
                                            <thead>
                                                <tr class="bg-slate-50">
                                                    <th class="px-2 py-1 text-left font-semibold">Date</th>
                                                    <th class="px-2 py-1 text-left font-semibold">Description</th>
                                                    <th class="px-2 py-1 text-right font-semibold">Charges</th>
                                                    <th class="px-2 py-1 text-right font-semibold">Credit</th>
                                                </tr>
                                            </thead>
                                            <tbody id="table-lines">
                                                <!-- Dynamic Rows -->
                                            </tbody>
                                            <tfoot>
                                                <tr>
                                                    <td class="px-2 py-1"></td>
                                                    <td class="px-2 py-1 text-right font-semibold">Total</td>
                                                    <td class="px-2 py-1 text-right font-semibold" id="inv-total"></td>
                                                    <td class="px-2 py-1 text-right font-semibold" id="inv-advance">
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td class="px-2 py-1"></td>
                                                    <td class="px-2 py-1 text-right font-semibold">Balance</td>
                                                    <td class="px-2 py-1 text-right"></td>
                                                    <td class="px-2 py-1 text-right font-semibold" id="inv-balance">
                                                    </td>
                                                </tr>
                                            </tfoot>
                                        </table>

                                        <div class="mt-10 text-center">
                                            <p>Please Visit Us Again</p>
                                            <p>Thank You</p>
                                        </div>
                                    </div>
                                </div>

                                <!-- Expenses & actions (screen only) -->
                                <div class="mt-6 space-y-5 print:hidden">
                                    <!-- Add Expense -->
                                    <div class="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
                                        <h3 class="text-sm font-semibold text-slate-700 uppercase tracking-widest mb-3">
                                            Additional Expenses
                                        </h3>
                                        <div id="expense-error"
                                            class="hidden mb-3 rounded-lg bg-red-50 border border-red-200 p-2 text-xs text-red-700">
                                        </div>
                                        <div id="expense-success"
                                            class="hidden mb-3 rounded-lg bg-emerald-50 border border-emerald-200 p-2 text-xs text-emerald-700">
                                        </div>

                                        <div class="flex flex-wrap gap-3 items-end">
                                            <div class="flex-1 min-w-[180px]">
                                                <label
                                                    class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Description</label>
                                                <input type="text" id="expDesc"
                                                    class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60"
                                                    placeholder="e.g. Restaurant, Airport pickup" />
                                            </div>
                                            <div class="w-40">
                                                <label
                                                    class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Amount
                                                    (LKR)</label>
                                                <input type="number" id="expAmount" min="1"
                                                    class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary/60" />
                                            </div>
                                            <button type="button" id="btn-add-expense" onclick="addExpense()"
                                                class="rounded-lg bg-primary px-5 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 transition shadow">
                                                ➕ Add Expense
                                            </button>
                                        </div>
                                        <p id="exp-info-msg" class="hidden mt-3 text-[11px] text-slate-500">These
                                            expenses are included in the total amount above.</p>
                                    </div>

                                    <!-- Record Balance Payment -->
                                    <div id="payment-panel"
                                        class="hidden bg-white border border-amber-200 rounded-2xl p-5 shadow-sm relative">
                                        <h3
                                            class="text-sm font-semibold text-amber-700 uppercase tracking-widest mb-3 flex items-center gap-2">
                                            💳 Record Balance Payment
                                        </h3>
                                        <div class="rounded-lg bg-amber-50 border border-amber-200 p-4 mb-4">
                                            <div class="grid grid-cols-3 gap-4 text-sm">
                                                <div class="text-center">
                                                    <p class="text-[11px] text-slate-500 mb-1">Total Invoice</p>
                                                    <p class="font-bold text-slate-900" id="pay-total"></p>
                                                </div>
                                                <div class="text-center">
                                                    <p class="text-[11px] text-emerald-600 mb-1">Paid So Far</p>
                                                    <p class="font-bold text-emerald-700" id="pay-adv"></p>
                                                </div>
                                                <div class="text-center">
                                                    <p class="text-[11px] text-amber-600 mb-1">Balance Due</p>
                                                    <p class="font-bold text-amber-700 text-lg" id="pay-bal"></p>
                                                </div>
                                            </div>
                                            <div class="mt-3">
                                                <div class="flex justify-between text-[10px] text-slate-500 mb-1">
                                                    <span>Payment Progress</span>
                                                    <span id="pay-pct-text">0% paid</span>
                                                </div>
                                                <div class="h-2 rounded-full bg-slate-200 overflow-hidden">
                                                    <div id="pay-pct-bar"
                                                        class="h-full rounded-full transition-all bg-amber-500"
                                                        style="width: 0%"></div>
                                                </div>
                                            </div>
                                        </div>

                                        <div id="pay-error"
                                            class="hidden mb-3 rounded-lg bg-red-50 border border-red-200 p-2 text-xs text-red-700">
                                        </div>
                                        <div id="pay-success"
                                            class="hidden mb-3 rounded-lg bg-emerald-50 border border-emerald-200 p-2 text-xs text-emerald-700">
                                        </div>

                                        <div class="flex flex-wrap gap-3 items-end">
                                            <div class="flex-1 min-w-[200px]">
                                                <label
                                                    class="block text-xs font-semibold uppercase tracking-wider text-amber-700 mb-1.5">Payment
                                                    Amount (LKR)</label>
                                                <div class="flex gap-2">
                                                    <input type="number" id="payAmount" min="1"
                                                        class="flex-1 rounded-lg border border-amber-300 bg-white px-3 py-2.5 text-sm text-slate-900 focus:outline-none focus:ring-2 focus:ring-amber-400" />
                                                    <button type="button" onclick="setFullPay()"
                                                        class="rounded-lg border border-amber-300 bg-white px-3 py-2 text-xs font-semibold text-amber-700 hover:bg-amber-100 transition whitespace-nowrap">
                                                        Pay Full Balance
                                                    </button>
                                                </div>
                                            </div>
                                            <button id="btn-record" onclick="recordBalance()"
                                                class="rounded-lg bg-amber-500 px-5 py-2.5 text-sm font-semibold text-white hover:bg-amber-600 transition shadow">
                                                🧾 Record Payment
                                            </button>
                                        </div>
                                        <p class="text-[11px] text-amber-600 mt-3">After recording, the invoice and
                                            balance will update automatically.</p>
                                    </div>

                                    <div id="fully-paid-panel"
                                        class="hidden rounded-2xl border border-emerald-200 bg-emerald-50 p-5 text-center">
                                        <div class="text-emerald-500 text-3xl mb-2">✅</div>
                                        <p class="text-sm font-bold text-emerald-700">Fully Paid</p>
                                        <p class="text-xs text-emerald-600 mt-1" id="fully-paid-text"></p>
                                    </div>

                                    <div class="flex flex-wrap gap-3 mt-2">
                                        <a href="${pageContext.request.contextPath}/admin/reservations.jsp"
                                            class="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-5 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">
                                            ? Back to Reservations
                                        </a>
                                        <a id="btn-edit-link" href="#"
                                            class="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-5 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">
                                            ?? Edit Reservation
                                        </a>
                                        <button onclick="window.print()"
                                            class="inline-flex items-center gap-1.5 rounded-lg bg-primary px-5 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 transition shadow ml-auto">
                                            🖨? Print / Save PDF
                                        </button>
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
                    const resId = urlParams.get('id');
                    let currentBill = null;
                    let expenses = [];
                    let rooms = [];
                    let curBalance = 0;

                    function fmtDate(d) {
                        return d ? new Date(d).toLocaleDateString('en-GB', { day: '2-digit', month: 'long', year: 'numeric' }) : '—';
                    }

                    async function loadData() {
                        if (!resId) {
                            document.getElementById('loading').classList.add('hidden');
                            document.getElementById('error-container').classList.remove('hidden');
                            return;
                        }

                        document.getElementById('breadcrumb-id').innerText = resId;

                        try {
                            const res = await fetch(API_URL + '/reservations/' + resId, { headers: { 'Session-Id': SESSION_ID } });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message);

                            const rb = d.reservation || d;

                            const ci = new Date(rb.checkIn);
                            const co = new Date(rb.checkOut);
                            rb.nights = Math.max(1, Math.round((co.getTime() - ci.getTime()) / 86400000));

                            currentBill = rb;
                            expenses = d.expenses || [];
                            rooms = d.rooms || [];

                            renderBill();
                        } catch (e) {
                            document.getElementById('error-msg').innerText = '⚠? ' + (e.message || 'Failed to load bill');
                            document.getElementById('error-container').classList.remove('hidden');
                        } finally {
                            document.getElementById('loading').classList.add('hidden');
                        }
                    }

                    function renderBill() {
                        document.getElementById('error-container').classList.add('hidden');
                        document.getElementById('bill-container').classList.remove('hidden');

                        document.getElementById('inv-guest').innerText = currentBill.guestName || '—';
                        document.getElementById('inv-address').innerText = currentBill.address || '';
                        document.getElementById('inv-contact').innerText = currentBill.contactNumber || '—';

                        let roomsStr = currentBill.roomType;
                        if (rooms.length > 0) {
                            roomsStr = rooms.map(r => r.roomType).join(', ');
                        }
                        document.getElementById('inv-rooms').innerText = roomsStr;
                        document.getElementById('inv-folio').innerText = currentBill.reservationId;
                        document.getElementById('inv-checkin').innerText = fmtDate(currentBill.checkIn);
                        document.getElementById('inv-checkout').innerText = fmtDate(currentBill.checkOut);

                        const total = Number(currentBill.totalCost) || 0;
                        const advance = Number(currentBill.advancePayment) || 0;
                        curBalance = Math.max(0, total - advance);

                        const expensesTotal = expenses.reduce((s, e) => s + (Number(e.amount) || 0), 0);
                        const roomTotalWithTax = total - expensesTotal;
                        const roomSubtotal = roomTotalWithTax / 1.10;
                        const roomTax = roomTotalWithTax - roomSubtotal;

                        const roomLines = [];
                        if (rooms.length > 0) {
                            const grouped = {};
                            for (let r of rooms) {
                                const rate = Number(r.ratePerNight) || 0;
                                if (!grouped[r.roomType]) grouped[r.roomType] = { count: 0, totalRate: 0 };
                                grouped[r.roomType].count++;
                                grouped[r.roomType].totalRate += rate;
                            }
                            for (const [type, g] of Object.entries(grouped)) {
                                roomLines.push({ type, count: g.count, rate: g.totalRate / g.count, lineTotal: g.totalRate * currentBill.nights });
                            }
                        } else {
                            const fr = currentBill.nights > 0 ? roomSubtotal / currentBill.nights : 0;
                            roomLines.push({ type: currentBill.roomType, count: 1, rate: fr, lineTotal: roomSubtotal });
                        }

                        const tbody = document.getElementById('table-lines');
                        tbody.innerHTML = '';

                        // Render rooms
                        roomLines.forEach(line => {
                            const tr = document.createElement('tr');
                            tr.className = "border-b border-slate-200";
                            tr.innerHTML =
                                '<td class="px-2 py-1">' + fmtDate(currentBill.checkIn) + ' – ' + fmtDate(currentBill.checkOut) + '</td>' +
                                '<td class="px-2 py-1">' + line.type + ' Room' + (line.count > 1 ? ' × ' + line.count : '') + ' (' + currentBill.nights + ' night' + (currentBill.nights !== 1 ? 's' : '') + ') @ LKR ' + line.rate.toLocaleString(undefined, { minimumFractionDigits: 2 }) + ' / night</td>' +
                                '<td class="px-2 py-1 text-right">LKR ' + line.lineTotal.toLocaleString(undefined, { minimumFractionDigits: 2 }) + '</td>' +
                                '<td class="px-2 py-1"></td>';
                            tbody.appendChild(tr);
                        });
                        // Tax
                        const tx = document.createElement('tr');
                        tx.className = "border-b border-slate-200";
                        tx.innerHTML = '<td></td><td>Service Tax (10% on rooms)</td><td class="text-right">LKR ' + roomTax.toLocaleString(undefined, { minimumFractionDigits: 2 }) + '</td><td></td>';
                        tbody.appendChild(tx);
                        // Expenses
                        expenses.forEach(e => {
                            const tr = document.createElement('tr');
                            tr.className = "border-b border-slate-200";
                            tr.innerHTML =
                                '<td class="px-2 py-1">' + (e.expenseDate ? fmtDate(e.expenseDate) : '') + '</td>' +
                                '<td class="px-2 py-1">' + e.description + '</td>' +
                                '<td class="px-2 py-1 text-right">LKR ' + Number(e.amount).toLocaleString(undefined, { minimumFractionDigits: 2 }) + '</td>' +
                                '<td></td>';
                            tbody.appendChild(tr);
                        });
                        // Advance
                        if (advance > 0) {
                            const ad = document.createElement('tr');
                            ad.className = "border-b border-slate-200";
                            ad.innerHTML = '<td></td><td>Advance Payment</td><td></td><td class="text-right">LKR ' + advance.toLocaleString(undefined, { minimumFractionDigits: 2 }) + '</td>';
                            tbody.appendChild(ad);
                        }

                        document.getElementById('inv-total').innerText = 'LKR ' + total.toLocaleString(undefined, { minimumFractionDigits: 2 });
                        document.getElementById('inv-advance').innerText = advance > 0 ? 'LKR ' + advance.toLocaleString(undefined, { minimumFractionDigits: 2 }) : 'LKR 0.00';
                        document.getElementById('inv-balance').innerText = 'LKR ' + curBalance.toLocaleString(undefined, { minimumFractionDigits: 2 });

                        // UI logic
                        if (expenses.length > 0) document.getElementById('exp-info-msg').classList.remove('hidden');

                        const isCancelled = (currentBill.status || '').toLowerCase() === 'cancelled';
                        const payPanel = document.getElementById('payment-panel');
                        const fullPanel = document.getElementById('fully-paid-panel');

                        document.getElementById('btn-edit-link').href = API_URL + '/admin/reservations/edit.jsp?id=' + currentBill.reservationId;

                        if (isCancelled) {
                            payPanel.classList.add('hidden');
                            fullPanel.classList.add('hidden');
                        } else if (curBalance > 0) {
                            payPanel.classList.remove('hidden');
                            fullPanel.classList.add('hidden');

                            document.getElementById('pay-total').innerText = 'LKR ' + total.toLocaleString(undefined, { minimumFractionDigits: 2 });
                            document.getElementById('pay-adv').innerText = 'LKR ' + advance.toLocaleString(undefined, { minimumFractionDigits: 2 });
                            document.getElementById('pay-bal').innerText = 'LKR ' + curBalance.toLocaleString(undefined, { minimumFractionDigits: 2 });

                            const pct = total > 0 ? Math.min(100, (advance / total) * 100) : 0;
                            document.getElementById('pay-pct-text').innerText = pct.toFixed(0) + '% paid';
                            const pBar = document.getElementById('pay-pct-bar');
                            pBar.style.width = pct + '%';
                            if (pct >= 100) pBar.className = 'h-full rounded-full transition-all bg-emerald-500';
                            else pBar.className = 'h-full rounded-full transition-all bg-amber-500';

                            document.getElementById('payAmount').placeholder = 'Max: LKR ' + curBalance.toLocaleString(undefined, { minimumFractionDigits: 2 });
                            document.getElementById('payAmount').max = curBalance;
                        } else {
                            payPanel.classList.add('hidden');
                            fullPanel.classList.remove('hidden');
                            document.getElementById('fully-paid-text').innerText = 'Total of LKR ' + total.toLocaleString(undefined, { minimumFractionDigits: 2 }) + ' has been paid in full.';
                        }
                    }

                    function setFullPay() {
                        if (curBalance > 0) {
                            document.getElementById('payAmount').value = curBalance;
                        }
                    }

                    async function addExpense() {
                        const desc = document.getElementById('expDesc').value;
                        const amt = Number(document.getElementById('expAmount').value);
                        if (!desc.trim() || amt <= 0) return;

                        const btn = document.getElementById('btn-add-expense');
                        btn.disabled = true;
                        btn.innerText = '? Saving...';
                        document.getElementById('expense-error').classList.add('hidden');
                        document.getElementById('expense-success').classList.add('hidden');

                        try {
                            const res = await fetch(API_URL + '/expenses/reservation/' + currentBill.reservationId, {
                                method: 'POST',
                                headers: { 'Content-Type': 'application/json', 'Session-Id': SESSION_ID },
                                body: JSON.stringify({ description: desc.trim(), amount: amt })
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message);

                            document.getElementById('expense-success').innerText = '✅ Expense added successfully';
                            document.getElementById('expense-success').classList.remove('hidden');
                            document.getElementById('expDesc').value = '';
                            document.getElementById('expAmount').value = '';

                            setTimeout(() => document.getElementById('expense-success').classList.add('hidden'), 3000);
                            await loadData();
                        } catch (e) {
                            document.getElementById('expense-error').innerText = '⚠? ' + (e.message || 'Failed to add expense');
                            document.getElementById('expense-error').classList.remove('hidden');
                        } finally {
                            btn.disabled = false;
                            btn.innerText = '➕ Add Expense';
                        }
                    }

                    async function recordBalance() {
                        const amt = Number(document.getElementById('payAmount').value);
                        if (amt <= 0) return;

                        const btn = document.getElementById('btn-record');
                        btn.disabled = true;
                        btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin mr-1"></i> Recording...';
                        document.getElementById('pay-error').classList.add('hidden');
                        document.getElementById('pay-success').classList.add('hidden');

                        try {
                            const res = await fetch(API_URL + '/reservations/' + currentBill.reservationId + '/pay-balance', {
                                method: 'POST',
                                headers: { 'Content-Type': 'application/json', 'Session-Id': SESSION_ID },
                                body: JSON.stringify({ amount: amt })
                            });
                            const d = await res.json();
                            if (!res.ok || d.success === false) throw new Error(d.message);

                            document.getElementById('pay-success').innerHTML = '<i class="fa-solid fa-circle-check mr-1"></i> Payment of LKR ' + amt.toLocaleString() + ' recorded successfully!';
                            document.getElementById('pay-success').classList.remove('hidden');
                            document.getElementById('payAmount').value = '';

                            setTimeout(() => document.getElementById('pay-success').classList.add('hidden'), 3000);
                            await loadData();
                        } catch (e) {
                            document.getElementById('pay-error').innerHTML = '<i class="fa-solid fa-triangle-exclamation mr-1"></i> ' + (e.message || 'Failed to record payment');
                            document.getElementById('pay-error').classList.remove('hidden');
                        } finally {
                            btn.disabled = false;
                            btn.innerHTML = '<i class="fa-solid fa-money-bill-transfer mr-1"></i> Record Payment';
                        }
                    }

                    document.addEventListener('DOMContentLoaded', loadData);
                </script>
            </body>

            </html>