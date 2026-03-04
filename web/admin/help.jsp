<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "dashboard" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null || (!"ADMIN".equalsIgnoreCase(currentUser.getRole().name()) &&
            !"STAFF".equalsIgnoreCase(currentUser.getRole().name()))) { response.sendRedirect(request.getContextPath()
            + "/admin/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>Help & Support - Admin - OceanView</title>
                <jsp:include page="includes/head.jsp" />
            </head>

            <body class="min-h-screen bg-slate-50 text-slate-900 flex flex-col">
                <jsp:include page="includes/header.jsp" />

                <div class="flex flex-1 overflow-hidden">
                    <jsp:include page="includes/sidebar.jsp" />

                    <main class="flex-1 overflow-auto bg-slate-50 p-6">
                        <div class="space-y-6">
                            <!-- Header -->
                            <div class="bg-white border border-slate-200 rounded-2xl p-6 shadow-sm">
                                <div class="flex items-center gap-3 mb-2">
                                    <div class="h-10 w-10 rounded-xl bg-primary/10 flex items-center justify-center">
                                        <i class="fa-solid fa-circle-question text-primary text-lg"></i>
                                    </div>
                                    <div>
                                        <h2 class="text-xl font-bold">Help & Support</h2>
                                        <p class="text-xs text-slate-500">Ocean View Resort — Admin Portal Guide</p>
                                    </div>
                                </div>
                                <p class="text-sm text-slate-600 mt-2">
                                    Everything you need to know about managing reservations, rooms, billing, and users.
                                </p>
                            </div>

                            <!-- Quick Links -->
                            <div class="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-6 gap-3">
                                <a href="${pageContext.request.contextPath}/admin/dashboard.jsp"
                                    class="flex flex-col items-center gap-1.5 rounded-xl border border-slate-200 bg-white p-4 hover:border-primary hover:bg-primary/5 transition shadow-sm text-center">
                                    <i class="fa-solid fa-chart-line text-primary text-lg"></i>
                                    <span class="text-xs font-semibold text-slate-700">Dashboard</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/admin/reservations.jsp"
                                    class="flex flex-col items-center gap-1.5 rounded-xl border border-slate-200 bg-white p-4 hover:border-primary hover:bg-primary/5 transition shadow-sm text-center">
                                    <i class="fa-solid fa-calendar-check text-primary text-lg"></i>
                                    <span class="text-xs font-semibold text-slate-700">Reservations</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/admin/rooms.jsp"
                                    class="flex flex-col items-center gap-1.5 rounded-xl border border-slate-200 bg-white p-4 hover:border-primary hover:bg-primary/5 transition shadow-sm text-center">
                                    <i class="fa-solid fa-bed text-primary text-lg"></i>
                                    <span class="text-xs font-semibold text-slate-700">Rooms</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/admin/room-types.jsp"
                                    class="flex flex-col items-center gap-1.5 rounded-xl border border-slate-200 bg-white p-4 hover:border-primary hover:bg-primary/5 transition shadow-sm text-center">
                                    <i class="fa-solid fa-tags text-primary text-lg"></i>
                                    <span class="text-xs font-semibold text-slate-700">Room Types</span>
                                </a>
                                <a href="${pageContext.request.contextPath}/admin/users.jsp"
                                    class="flex flex-col items-center gap-1.5 rounded-xl border border-slate-200 bg-white p-4 hover:border-primary hover:bg-primary/5 transition shadow-sm text-center">
                                    <i class="fa-solid fa-users text-primary text-lg"></i>
                                    <span class="text-xs font-semibold text-slate-700">Users</span>
                                </a>
                            </div>

                            <div class="grid grid-cols-1 xl:grid-cols-3 gap-6">

                                <!-- Left: Guides -->
                                <div class="xl:col-span-2 space-y-5">
                                    <!-- Making a Reservation -->
                                    <div class="bg-white border border-slate-200 rounded-2xl p-6 shadow-sm">
                                        <h3
                                            class="text-sm font-semibold text-primary uppercase tracking-widest mb-4 flex items-center gap-2">
                                            <i class="fa-solid fa-calendar-plus text-xs"></i> Making a Reservation
                                        </h3>
                                        <ol class="space-y-3 text-sm text-slate-700">
                                            <li class="flex gap-3">
                                                <span
                                                    class="flex-shrink-0 h-6 w-6 rounded-full bg-primary/10 text-primary text-xs font-bold flex items-center justify-center">1</span>
                                                <span>Go to <strong>Reservations → + New Reservation</strong> or click
                                                    the button on the Dashboard.</span>
                                            </li>
                                            <li class="flex gap-3">
                                                <span
                                                    class="flex-shrink-0 h-6 w-6 rounded-full bg-primary/10 text-primary text-xs font-bold flex items-center justify-center">2</span>
                                                <span>Enter <strong>guest details</strong> (name, contact number,
                                                    address).</span>
                                            </li>
                                            <li class="flex gap-3">
                                                <span
                                                    class="flex-shrink-0 h-6 w-6 rounded-full bg-primary/10 text-primary text-xs font-bold flex items-center justify-center">3</span>
                                                <span>Select <strong>check-in and check-out dates</strong>.</span>
                                            </li>
                                            <li class="flex gap-3">
                                                <span
                                                    class="flex-shrink-0 h-6 w-6 rounded-full bg-primary/10 text-primary text-xs font-bold flex items-center justify-center">4</span>
                                                <span>Select one or more <strong>room types</strong> (Single, Double,
                                                    Suite, Family, Deluxe). For each type, enter the number of rooms
                                                    needed — rooms are auto-assigned.</span>
                                            </li>
                                            <li class="flex gap-3">
                                                <span
                                                    class="flex-shrink-0 h-6 w-6 rounded-full bg-primary/10 text-primary text-xs font-bold flex items-center justify-center">5</span>
                                                <span>Choose <strong>Full Payment</strong> or <strong>Advance
                                                        Payment</strong>.</span>
                                            </li>
                                            <li class="flex gap-3">
                                                <span
                                                    class="flex-shrink-0 h-6 w-6 rounded-full bg-primary/10 text-primary text-xs font-bold flex items-center justify-center">6</span>
                                                <span>Click <strong>Create Reservation</strong>. The cost summary shows
                                                    the breakdown in real-time.</span>
                                            </li>
                                        </ol>
                                    </div>

                                    <!-- Managing Rooms -->
                                    <div class="bg-white border border-slate-200 rounded-2xl p-6 shadow-sm">
                                        <h3
                                            class="text-sm font-semibold text-primary uppercase tracking-widest mb-4 flex items-center gap-2">
                                            <i class="fa-solid fa-bed text-xs"></i> Managing Rooms & Room Types
                                        </h3>
                                        <div class="space-y-3 text-sm text-slate-700">
                                            <div class="flex gap-3">
                                                <i class="fa-solid fa-tags text-primary mt-0.5"></i>
                                                <div><strong>Room Types</strong> — Create and manage room categories
                                                    (e.g., Single, Deluxe). Each type has a rate per night, max
                                                    occupancy, and description.</div>
                                            </div>
                                            <div class="flex gap-3">
                                                <i class="fa-solid fa-door-open text-primary mt-0.5"></i>
                                                <div><strong>Add Rooms</strong> — Go to <strong>Rooms → + Add
                                                        Room</strong>. Assign a room number, type, and save.</div>
                                            </div>
                                            <div class="flex gap-3">
                                                <i class="fa-solid fa-toggle-on text-primary mt-0.5"></i>
                                                <div><strong>Disable / Enable</strong> — Toggle a room's availability.
                                                    Disabled rooms won't appear in reservation forms.</div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- Billing & Payments -->
                                    <div class="bg-white border border-slate-200 rounded-2xl p-6 shadow-sm">
                                        <h3
                                            class="text-sm font-semibold text-primary uppercase tracking-widest mb-4 flex items-center gap-2">
                                            <i class="fa-solid fa-file-invoice-dollar text-xs"></i> Billing & Payments
                                        </h3>
                                        <div class="space-y-3 text-sm text-slate-700">
                                            <div class="flex gap-3">
                                                <i class="fa-solid fa-receipt text-primary mt-0.5"></i>
                                                <div><strong>View Invoice</strong> — From the Reservations list, click
                                                    <strong>🧾 Bill</strong>.
                                                </div>
                                            </div>
                                            <div class="flex gap-3">
                                                <i class="fa-solid fa-money-bill-transfer text-primary mt-0.5"></i>
                                                <div><strong>Record Balance Payment</strong> — Use the payment section
                                                    to record partial or full balance payments.</div>
                                            </div>
                                            <div class="flex gap-3">
                                                <i class="fa-solid fa-cart-plus text-primary mt-0.5"></i>
                                                <div><strong>Add Expenses</strong> — Use "Additional Expenses" to add
                                                    charges like restaurant, spa, airport pickup.</div>
                                            </div>
                                            <div class="flex gap-3">
                                                <i class="fa-solid fa-print text-primary mt-0.5"></i>
                                                <div><strong>Print Invoice</strong> — Click <strong>🖨️ Print / Save
                                                        PDF</strong>. Only the invoice prints.</div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- Managing Users -->
                                    <div class="bg-white border border-slate-200 rounded-2xl p-6 shadow-sm">
                                        <h3
                                            class="text-sm font-semibold text-primary uppercase tracking-widest mb-4 flex items-center gap-2">
                                            <i class="fa-solid fa-users text-xs"></i> Managing Users
                                        </h3>
                                        <div class="space-y-3 text-sm text-slate-700">
                                            <div class="flex gap-3">
                                                <i class="fa-solid fa-eye text-primary mt-0.5"></i>
                                                <div><strong>View User</strong> — See all details: name, email, contact,
                                                    role, account status, login attempts, and reservation history.</div>
                                            </div>
                                            <div class="flex gap-3">
                                                <i class="fa-solid fa-lock text-primary mt-0.5"></i>
                                                <div><strong>Lock / Unlock</strong> — Lock a user to prevent login.
                                                    Unlock to restore access. Accounts auto-lock after 3 failed
                                                    attempts.</div>
                                            </div>
                                            <div class="flex gap-3">
                                                <i class="fa-solid fa-rotate text-primary mt-0.5"></i>
                                                <div><strong>Reset Attempts</strong> — Resets the failed login counter
                                                    to 0.</div>
                                            </div>
                                        </div>
                                    </div>
                                </div>

                                <!-- Right: FAQ & Contact -->
                                <div class="space-y-5">
                                    <!-- FAQ -->
                                    <div class="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
                                        <h3
                                            class="text-sm font-semibold text-slate-700 uppercase tracking-widest mb-4 flex items-center gap-2">
                                            <i class="fa-solid fa-comments text-primary"></i> FAQ
                                        </h3>
                                        <div class="mb-4 relative">
                                            <i
                                                class="fa-solid fa-magnifying-glass absolute left-3 top-2.5 text-slate-400 text-xs"></i>
                                            <input type="text" id="faq-search" oninput="filterFaqs()"
                                                placeholder="Search FAQs..."
                                                class="w-full rounded-lg border border-slate-300 bg-white pl-8 pr-3 py-2 text-sm text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-primary/60" />
                                        </div>
                                        <div id="faq-list" class="space-y-1">
                                            <!-- FAQs rendered by JS -->
                                        </div>
                                        <div id="no-faqs" class="hidden text-xs text-slate-500 text-center py-4">No FAQs
                                            match your search.</div>
                                    </div>

                                    <!-- Contact Info -->
                                    <div class="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm">
                                        <h3
                                            class="text-sm font-semibold text-slate-700 uppercase tracking-widest mb-4 flex items-center gap-2">
                                            <i class="fa-solid fa-headset text-primary"></i> Contact Support
                                        </h3>
                                        <div class="space-y-3 text-sm">
                                            <div class="flex items-center gap-3">
                                                <div
                                                    class="h-8 w-8 rounded-lg bg-primary/10 flex items-center justify-center">
                                                    <i class="fa-solid fa-envelope text-primary text-xs"></i>
                                                </div>
                                                <div>
                                                    <p class="text-[10px] text-slate-500">Email</p>
                                                    <p class="text-xs font-semibold text-slate-800">admin@oceanview.com
                                                    </p>
                                                </div>
                                            </div>
                                            <div class="flex items-center gap-3">
                                                <div
                                                    class="h-8 w-8 rounded-lg bg-primary/10 flex items-center justify-center">
                                                    <i class="fa-solid fa-phone text-primary text-xs"></i>
                                                </div>
                                                <div>
                                                    <p class="text-[10px] text-slate-500">Phone</p>
                                                    <p class="text-xs font-semibold text-slate-800">+94 11 234 5678</p>
                                                </div>
                                            </div>
                                            <div class="flex items-center gap-3">
                                                <div
                                                    class="h-8 w-8 rounded-lg bg-primary/10 flex items-center justify-center">
                                                    <i class="fa-solid fa-location-dot text-primary text-xs"></i>
                                                </div>
                                                <div>
                                                    <p class="text-[10px] text-slate-500">Address</p>
                                                    <p class="text-xs font-semibold text-slate-800">123 Beachside Road,
                                                        Colombo, Sri Lanka</p>
                                                </div>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- System Info -->
                                    <div class="bg-slate-50 border border-slate-200 rounded-2xl p-5">
                                        <p
                                            class="text-[10px] text-slate-400 uppercase tracking-widest font-semibold mb-2">
                                            System</p>
                                        <div class="space-y-1 text-xs text-slate-500">
                                            <p><strong class="text-slate-700">Application:</strong> Ocean View Resort
                                                Admin Portal</p>
                                            <p><strong class="text-slate-700">Version:</strong> 2.0.0 (JSP)</p>
                                            <p><strong class="text-slate-700">Session:</strong> Managed by Servlet
                                                Sandbox</p>
                                        </div>
                                    </div>
                                </div>

                            </div>
                        </div>
                    </main>
                </div>

                <script>
                    const faqs = [
                        { q: 'How do I reset a customer password?', a: 'Go to Manage Users → find the user → click Edit → set a new password and save.' },
                        { q: 'Why does the room still show "Available" after booking?', a: 'Rooms are filtered by date. A room may be available for other dates.' },
                        { q: "A customer's account is locked. How do I unlock it?", a: 'Go to Manage Users → find the user → click "Unlock".' },
                        { q: 'Can I add extra charges after a reservation is created?', a: 'Yes. Open the reservation\'s Bill page and use the "Additional Expenses" section.' },
                        { q: 'How do I record a balance payment?', a: 'Open the Bill for the reservation. Use the payment section.' },
                        { q: 'How is the total cost calculated?', a: 'Total = (sum of all room rates × nights) + 10% service tax + any additional expenses.' },
                        { q: 'How do I print an invoice?', a: 'Open the Bill page for a reservation and click "Print / Save PDF".' }
                    ];

                    let openFaqIdx = null;

                    function renderFaqs() {
                        const term = document.getElementById('faq-search').value.toLowerCase();
                        const list = document.getElementById('faq-list');
                        list.innerHTML = '';

                        let count = 0;
                        faqs.forEach((f, idx) => {
                            if (term && !f.q.toLowerCase().includes(term) && !f.a.toLowerCase().includes(term)) return;
                            count++;

                            const isOpen = openFaqIdx === idx;

                            const div = document.createElement('div');
                            div.className = "border border-slate-200 rounded-lg overflow-hidden";
                            div.innerHTML = `
                    <button type="button" onclick="toggleFaq(\${idx})" class="w-full text-left flex items-center justify-between px-3 py-2.5 hover:bg-slate-50 transition">
                        <span class="text-xs font-medium text-slate-800 pr-2">\${f.q}</span>
                        <i class="fa-solid fa-chevron-down text-[10px] text-slate-400 transition-transform \${isOpen ? 'rotate-180' : ''}"></i>
                    </button>
                    \${isOpen ? `< div class="px-3 pb-3 text-xs text-slate-600 border-t border-slate-100 pt-2" >\${ f.a }</div > ` : ''}
                `;
                            list.appendChild(div);
                        });

                        if (count === 0) {
                            document.getElementById('no-faqs').classList.remove('hidden');
                        } else {
                            document.getElementById('no-faqs').classList.add('hidden');
                        }
                    }

                    window.toggleFaq = function (idx) {
                        openFaqIdx = openFaqIdx === idx ? null : idx;
                        renderFaqs();
                    };

                    window.filterFaqs = function () {
                        renderFaqs();
                    };

                    document.addEventListener('DOMContentLoaded', renderFaqs);
                </script>
            </body>

            </html>