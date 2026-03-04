<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "reservations" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null) { response.sendRedirect(request.getContextPath() + "/customer/login.jsp" ); return; }
            String billId=request.getParameter("id"); %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>Reservation Invoice - OceanView</title>
                <!-- Use relative paths to include head/header since we are in a subfolder -->
                <jsp:include page="../includes/head.jsp" />
                <style>
                    .hidden {
                        display: none !important;
                    }

                    @media print {
                        .print\:hidden {
                            display: none !important;
                        }

                        .print\:max-w-none {
                            max-width: none !important;
                        }
                    }
                </style>
            </head>

            <body class="bg-slate-50 text-slate-900 flex flex-col min-h-screen">
                <div class="print:hidden">
                    <jsp:include page="../includes/header.jsp" />
                </div>

                <main class="flex-1 w-full max-w-7xl mx-auto px-6 py-8 flex gap-8">
                    <div class="print:hidden">
                        <jsp:include page="../includes/sidebar.jsp" />
                    </div>

                    <section class="flex-1">
                        <div id="loading" class="flex items-center justify-center py-24 text-slate-500 text-sm">
                            <span class="text-3xl mr-3">???</span>Loading bill...
                        </div>

                        <div id="error"
                            class="hidden rounded-2xl border border-red-200 bg-red-50 p-8 text-center text-red-600 text-sm">
                            <span id="error-msg">Reservation not found.</span>
                            <div class="mt-4">
                                <a href="${pageContext.request.contextPath}/customer/dashboard/reservations.jsp"
                                    class="rounded-lg border border-red-300 bg-white px-4 py-2 text-xs font-semibold text-red-600 hover:bg-red-50 transition">
                                    ?? Back to Reservations
                                </a>
                            </div>
                        </div>

                        <div id="bill-content" class="hidden text-slate-900 max-w-2xl mx-auto print:max-w-none">
                            <!-- Breadcrumb -->
                            <div class="flex items-center gap-2 mb-6 print:hidden">
                                <a href="${pageContext.request.contextPath}/customer/dashboard/reservations.jsp"
                                    class="text-xs text-primary hover:underline">?? Back to Reservations</a>
                                <span class="text-slate-300 text-xs">/</span>
                                <span class="text-xs text-slate-500" id="res-id-nav">Reservation #</span>
                            </div>

                            <!-- Bill Card -->
                            <div class="bg-white border border-slate-200 rounded-2xl shadow-sm overflow-hidden">
                                <!-- Header -->
                                <div class="bg-gradient-to-r from-primary to-blue-600 px-6 py-6 text-white">
                                    <div class="flex items-start justify-between">
                                        <div>
                                            <p class="text-xs uppercase tracking-widest opacity-80 mb-1">Ocean View
                                                Resort</p>
                                            <h2 class="text-2xl font-bold mb-1">Reservation Invoice</h2>
                                            <p class="text-sm opacity-80" id="res-id-title">#</p>
                                        </div>
                                        <span id="res-status"
                                            class="inline-flex items-center rounded-full px-3 py-1 text-xs font-bold border bg-white"></span>
                                    </div>
                                </div>

                                <div class="p-6 space-y-6">
                                    <!-- Guest Info -->
                                    <div>
                                        <h3 class="text-xs font-semibold uppercase tracking-widest text-slate-500 mb-3">
                                            Guest Information</h3>
                                        <div class="grid grid-cols-2 gap-3 text-sm">
                                            <div>
                                                <p class="text-xs text-slate-500">Name</p>
                                                <p class="font-semibold text-slate-900" id="g-name"></p>
                                            </div>
                                            <div>
                                                <p class="text-xs text-slate-500">Contact</p>
                                                <p class="font-semibold text-slate-900" id="g-contact"></p>
                                            </div>
                                            <div class="col-span-2">
                                                <p class="text-xs text-slate-500">Address</p>
                                                <p class="font-semibold text-slate-900" id="g-address"></p>
                                            </div>
                                        </div>
                                    </div>

                                    <div class="border-t border-slate-200"></div>

                                    <!-- Stay Details -->
                                    <div>
                                        <h3 class="text-xs font-semibold uppercase tracking-widest text-slate-500 mb-3">
                                            Stay Details</h3>
                                        <div class="grid grid-cols-2 gap-3 text-sm">
                                            <div>
                                                <p class="text-xs text-slate-500">Room Type</p>
                                                <p class="font-semibold text-slate-900">???? <span id="s-room"></span>
                                                </p>
                                            </div>
                                            <div>
                                                <p class="text-xs text-slate-500">Nights</p>
                                                <p class="font-semibold text-slate-900" id="s-nights"></p>
                                            </div>
                                            <div>
                                                <p class="text-xs text-slate-500">Check-in</p>
                                                <p class="font-semibold text-slate-900" id="s-checkin"></p>
                                            </div>
                                            <div>
                                                <p class="text-xs text-slate-500">Check-out</p>
                                                <p class="font-semibold text-slate-900" id="s-checkout"></p>
                                            </div>
                                        </div>
                                    </div>

                                    <div class="border-t border-slate-200"></div>

                                    <!-- Cost Breakdown -->
                                    <div>
                                        <h3 class="text-xs font-semibold uppercase tracking-widest text-slate-500 mb-3">
                                            Cost Breakdown</h3>
                                        <div class="space-y-2 text-sm text-slate-700">
                                            <div class="flex justify-between"><span id="c-rate-lbl">Room
                                                    Rate</span><span class="font-medium" id="c-subtotal"></span></div>
                                            <div class="flex justify-between"><span>Service Tax (10%)</span><span
                                                    class="font-medium" id="c-tax"></span></div>
                                            <div
                                                class="border-t border-slate-200 pt-3 flex justify-between items-center">
                                                <span class="font-bold text-slate-900 text-base">Total
                                                    Amount</span><span class="font-bold text-primary text-2xl"
                                                    id="c-total"></span></div>
                                        </div>
                                    </div>

                                    <!-- Payment Status -->
                                    <div id="payment-status-section" class="hidden">
                                        <div class="border-t border-slate-200 my-6"></div>
                                        <h3 class="text-xs font-semibold uppercase tracking-widest text-slate-500 mb-3">
                                            Payment Status</h3>
                                        <div class="space-y-2 text-sm">
                                            <div class="flex justify-between"><span class="text-slate-600"
                                                    id="p-adv-lbl">Advance</span><span id="p-adv-val"
                                                    class="font-semibold text-amber-600"></span></div>
                                            <div class="flex justify-between"><span id="p-bal-lbl"
                                                    class="font-bold text-amber-700">Balance</span><span id="p-bal-val"
                                                    class="font-bold text-base text-amber-600"></span></div>
                                            <div class="mt-2"
                                                id="p-progress-container text-amber-600 text-emerald-600 text-amber-700 text-emerald-700">
                                                <div class="flex justify-between text-[11px] text-slate-500 mb-1">
                                                    <span>Payment Progress</span><span id="p-pct"></span></div>
                                                <div class="h-2 rounded-full bg-slate-100 overflow-hidden">
                                                    <div id="p-bar" class="h-full rounded-full bg-primary"
                                                        style="width: 0%"></div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- Pending Instructions / Proof Upload -->
                                    <div id="pending-actions" class="hidden">
                                        <div class="border-t border-slate-200 my-6"></div>
                                        <div class="space-y-4">
                                            <div>
                                                <h3
                                                    class="text-xs font-semibold uppercase tracking-widest text-slate-500 mb-3">
                                                    How to Pay Advance</h3>
                                                <p class="text-xs text-slate-600 mb-2">Please transfer the advance to
                                                    the resort bank account below and upload your receipt.</p>
                                                <div
                                                    class="rounded-lg border border-slate-200 bg-slate-50 p-3 text-xs text-slate-700 space-y-1">
                                                    <p><strong>Account Name:</strong> Ocean View Resort</p>
                                                    <p><strong>Bank:</strong> Bank of Ceylon</p>
                                                    <p><strong>Branch:</strong> Colombo Main</p>
                                                    <p><strong>Account No:</strong> 1234567890</p>
                                                    <p><strong>SWIFT Code:</strong> BCEYLKLX</p>
                                                    <p class="pt-1 text-amber-700 font-semibold" id="suggested-adv">
                                                        Suggested advance: LKR 0</p>
                                                </div>
                                            </div>
                                            <div class="print:hidden">
                                                <h3
                                                    class="text-xs font-semibold uppercase tracking-widest text-slate-500 mb-2">
                                                    Upload Payment Proof</h3>
                                                <div id="upload-error"
                                                    class="hidden mb-2 rounded-lg bg-red-50 border border-red-200 p-2 text-[11px] text-red-700">
                                                </div>
                                                <div id="upload-success"
                                                    class="hidden mb-2 rounded-lg bg-emerald-50 border border-emerald-200 p-2 text-[11px] text-emerald-700">
                                                </div>
                                                <div
                                                    class="flex flex-col sm:flex-row gap-3 items-start sm:items-center">
                                                    <input type="file" id="proofFile" accept="image/*,application/pdf"
                                                        class="text-xs text-slate-600 file:mr-2 file:py-1.5 file:px-3 file:rounded-md file:border-0 file:text-xs file:font-semibold file:bg-primary/10 file:text-primary hover:file:bg-primary/20" />
                                                    <button type="button" id="btn-upload" onclick="handleUpload()"
                                                        class="inline-flex items-center gap-1.5 rounded-lg bg-primary px-4 py-1.5 text-xs font-semibold text-white hover:bg-primary/90 transition disabled:opacity-60">Upload
                                                        Receipt</button>
                                                </div>
                                                <p id="existing-proof" class="mt-2 text-[11px] text-slate-500 hidden">
                                                    Latest proof on file: <a id="proof-link" href="#" target="_blank"
                                                        rel="noreferrer" class="text-primary underline">View
                                                        document</a>
                                                </p>
                                            </div>
                                        </div>
                                    </div>

                                </div>

                                <div
                                    class="border-t border-slate-200 px-6 py-4 bg-slate-50 flex flex-wrap gap-3 print:hidden">
                                    <a id="btn-edit" href="#"
                                        class="hidden inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-4 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">????
                                        Edit Reservation</a>
                                    <a href="${pageContext.request.contextPath}/customer/dashboard/reservations.jsp"
                                        class="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-4 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">??
                                        All Reservations</a>
                                    <button onclick="window.print()"
                                        class="inline-flex items-center gap-1.5 rounded-lg bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary/90 transition shadow ml-auto">????
                                        Print / Save PDF</button>
                                </div>
                            </div>

                            <p class="text-center text-xs text-slate-400 mt-4 print:hidden">
                                Viewing as <span class="font-semibold text-slate-600">
                                    <%= currentUser.getName() %>
                                        
                                </span> (<%= currentUser.getEmail() %>)
                            </p>
                        </div>
                    </section>
                </main>

                <script>
                    const API_URL = '${pageContext.request.contextPath}';
                    const SESSION_ID = '<%= session.getId() %>';
                    const BILL_ID = '<%= billId %>';

                    const fmtDate = (d) => {
                        if (!d) return '';
                        return new Date(d).toLocaleDateString('en-GB', { day: '2-digit', month: 'long', year: 'numeric' });
                    };
                    const statusCls = (s) => {
                        if (s === 'confirmed') return 'text-emerald-700 border-emerald-200';
                        if (s === 'pending') return 'text-amber-700 border-amber-200';
                        return 'text-slate-600 border-slate-200';
                    };

                    async function loadBill() {
                        if (!BILL_ID || BILL_ID === 'null') {
                            showError('Invalid reservation ID.');
                            return;
                        }
                        try {
                            const res = await fetch(API_URL + '/reservations/' + BILL_ID, {
                                headers: { 'Session-Id': SESSION_ID }
                            });
                            const data = await res.json();
                            if (data.success === false) throw new Error(data.message);
                            renderBill(data.reservation || data);
                        } catch (e) {
                            showError(e.message || 'Failed to load reservation');
                        }
                    }

                    function renderBill(r) {
                        document.getElementById('loading').classList.add('hidden');
                        document.getElementById('bill-content').classList.remove('hidden');

                        // Header
                        document.getElementById('res-id-nav').innerText = 'Reservation #' + r.reservationId;
                        document.getElementById('res-id-title').innerText = '#' + r.reservationId;
                        const sEl = document.getElementById('res-status');
                        sEl.innerText = r.status.toUpperCase();
                        sEl.className = 'inline-flex items-center rounded-full px-3 py-1 text-xs font-bold border bg-white ' + statusCls(r.status);

                        // Guest
                        document.getElementById('g-name').innerText = r.guestName;
                        document.getElementById('g-contact').innerText = r.contactNumber;
                        document.getElementById('g-address').innerText = r.address;

                        // Stay
                        const ci = new Date(r.checkIn);
                        const co = new Date(r.checkOut);
                        const nights = Math.max(1, Math.round((co.getTime() - ci.getTime()) / 86400000));
                        document.getElementById('s-room').innerText = r.roomType || 'Room';
                        document.getElementById('s-nights').innerText = nights + ' night(s)';
                        document.getElementById('s-checkin').innerText = fmtDate(ci);
                        document.getElementById('s-checkout').innerText = fmtDate(co);

                        // Cost
                        const total = Number(r.totalCost) || 0;
                        const advance = Number(r.advancePayment) || 0;
                        const balance = total - advance;
                        const subtotal = total / 1.10;
                        const tax = total - subtotal;
                        const reqAdv = Math.round(total * 0.3);

                        const fmtMoney = (v) => 'LKR ' + v.toLocaleString(undefined, { minimumFractionDigits: 2 });

                        document.getElementById('c-rate-lbl').innerText = 'Room Rate × ' + nights + ' night(s)';
                        document.getElementById('c-subtotal').innerText = fmtMoney(subtotal);
                        document.getElementById('c-tax').innerText = fmtMoney(tax);
                        document.getElementById('c-total').innerText = fmtMoney(total);

                        // Payment Status
                        if (r.status !== 'cancelled') {
                            document.getElementById('payment-status-section').classList.remove('hidden');

                            const pAdvLbl = document.getElementById('p-adv-lbl');
                            const pAdvVal = document.getElementById('p-adv-val');
                            const pBalLbl = document.getElementById('p-bal-lbl');
                            const pBalVal = document.getElementById('p-bal-val');

                            if (r.status === 'pending') {
                                pAdvLbl.innerText = 'Advance Required (req.)';
                                pAdvVal.innerText = fmtMoney(reqAdv);
                                pAdvVal.className = 'font-semibold text-amber-600';
                                pBalLbl.innerText = 'Status';
                                pBalLbl.className = 'font-bold text-amber-700';
                                pBalVal.innerText = 'Awaiting resort confirmation';
                                pBalVal.className = 'font-bold text-base text-amber-600';
                                document.getElementById('p-progress-container').classList.add('hidden');
                            } else {
                                pAdvLbl.innerText = 'Advance Paid';
                                pAdvVal.innerText = fmtMoney(advance);
                                pAdvVal.className = 'font-semibold ' + (advance > 0 ? 'text-emerald-600' : 'text-amber-600');

                                if (balance > 0) {
                                    pBalLbl.innerText = 'Balance Due at Check-in';
                                    pBalLbl.className = 'font-bold text-amber-700';
                                    pBalVal.innerText = fmtMoney(balance);
                                    pBalVal.className = 'font-bold text-base text-amber-600';
                                    document.getElementById('p-bar').className = 'h-full rounded-full bg-primary';
                                } else {
                                    pBalLbl.innerText = '? Fully Paid';
                                    pBalLbl.className = 'font-bold text-emerald-700';
                                    pBalVal.innerText = fmtMoney(balance);
                                    pBalVal.className = 'font-bold text-base text-emerald-600';
                                    document.getElementById('p-bar').className = 'h-full rounded-full bg-emerald-500';
                                }

                                document.getElementById('p-progress-container').classList.remove('hidden');
                                const pct = total > 0 ? Math.min(100, (advance / total) * 100) : 0;
                                document.getElementById('p-pct').innerText = pct.toFixed(0) + '%';
                                document.getElementById('p-bar').style.width = pct + '%';
                            }
                        } else {
                            document.getElementById('payment-status-section').classList.add('hidden');
                        }

                        // Pending Actions
                        if (r.status === 'pending') {
                            document.getElementById('pending-actions').classList.remove('hidden');
                            document.getElementById('suggested-adv').innerText = 'Suggested advance: ' + fmtMoney(reqAdv);
                        } else {
                            document.getElementById('pending-actions').classList.add('hidden');
                        }

                        // Proof
                        if (r.paymentProofUrl) {
                            document.getElementById('existing-proof').classList.remove('hidden');
                            document.getElementById('proof-link').href = r.paymentProofUrl.startsWith('/') ? r.paymentProofUrl : ('/' + r.paymentProofUrl);
                        }

                        // Edit button
                        if (r.status !== 'cancelled') {
                            document.getElementById('btn-edit').href = '${pageContext.request.contextPath}/customer/reservations/edit.jsp?id=' + r.reservationId;
                            document.getElementById('btn-edit').classList.remove('hidden');
                        }
                    }

                    function showError(msg) {
                        document.getElementById('loading').classList.add('hidden');
                        document.getElementById('error').classList.remove('hidden');
                        document.getElementById('error-msg').innerText = msg;
                    }

                    async function handleUpload() {
                        const fileInp = document.getElementById('proofFile');
                        const errEl = document.getElementById('upload-error');
                        const sucEl = document.getElementById('upload-success');
                        const btn = document.getElementById('btn-upload');

                        errEl.classList.add('hidden');
                        sucEl.classList.add('hidden');

                        if (!fileInp.files || fileInp.files.length === 0) {
                            errEl.innerText = "Please select a file to upload.";
                            errEl.classList.remove('hidden');
                            return;
                        }

                        btn.disabled = true;
                        btn.innerText = 'Uploading...';

                        try {
                            const formData = new FormData();
                            formData.append('file', fileInp.files[0]);
                            const r = await fetch(API_URL + '/reservations/' + BILL_ID + '/payment-proof', {
                                method: 'POST',
                                headers: { 'Session-Id': SESSION_ID },
                                body: formData,
                            });
                            const d = await r.json();
                            if (!r.ok || d.success === false) throw new Error(d.message || 'Failed to upload proof');

                            sucEl.innerText = 'Payment proof uploaded successfully. Your booking is under review.';
                            sucEl.classList.remove('hidden');
                            fileInp.value = '';

                            if (d.url) {
                                document.getElementById('existing-proof').classList.remove('hidden');
                                document.getElementById('proof-link').href = d.url.startsWith('/') ? d.url : ('/' + d.url);
                            }
                        } catch (e) {
                            errEl.innerText = e.message || 'Failed to upload proof';
                            errEl.classList.remove('hidden');
                        } finally {
                            btn.disabled = false;
                            btn.innerText = 'Upload Receipt';
                        }
                    }

                    document.addEventListener('DOMContentLoaded', loadBill);
                </script>
            </body>

            </html>
