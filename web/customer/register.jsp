<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <% // If already logged in, redirect if (session.getAttribute("user") !=null) {
        response.sendRedirect(request.getContextPath() + "/customer/dashboard/index.jsp" ); return; } %>
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <title>Customer Registration - OceanView</title>
            <jsp:include page="includes/head.jsp" />
            <style>
                .hidden {
                    display: none !important;
                }
            </style>
        </head>

        <body class="bg-gray-50 text-white min-h-screen">
            <jsp:include page="includes/header.jsp" />

            <div class="min-h-[85vh] bg-dark flex flex-col items-center justify-center px-4 py-12">
                <div
                    class="w-full max-w-2xl bg-black/40 border border-gray-700/70 rounded-2xl shadow-2xl p-8 backdrop-blur-md">
                    <div class="text-center mb-8">
                        <div class="inline-flex items-center gap-2 mb-2">
                            <span class="text-primary text-3xl">ðŸ›?ï¸?</span>
                            <span class="text-xl font-semibold tracking-[0.25em] uppercase">Ocean View</span>
                        </div>
                        <p class="text-xs uppercase tracking-[0.3em] text-gray-400">
                            Customer Registration
                        </p>
                    </div>

                    <form id="registerForm" onsubmit="submitRegister(event)">
                        <div id="errorMsg"
                            class="hidden mb-4 rounded-md bg-primary/10 border border-primary/40 p-3 text-sm text-red-300">
                        </div>
                        <div id="successMsg"
                            class="hidden mb-4 rounded-md bg-emerald-500/10 border border-emerald-500/40 p-3 text-sm text-emerald-200">
                        </div>

                        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                            <div>
                                <label class="block text-sm font-medium text-gray-200 mb-1">Full Name *</label>
                                <input type="text" id="name" required
                                    class="w-full rounded-lg border border-gray-700 bg-black/40 px-3 py-2 text-sm text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-primary" />
                            </div>
                            <div>
                                <label class="block text-sm font-medium text-gray-200 mb-1">Email *</label>
                                <input type="email" id="email" required
                                    class="w-full rounded-lg border border-gray-700 bg-black/40 px-3 py-2 text-sm text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-primary" />
                            </div>
                        </div>

                        <div class="grid grid-cols-1 md:grid-cols-2 gap-4 mt-4">
                            <div>
                                <label class="block text-sm font-medium text-gray-200 mb-1">Password * (min 8
                                    characters)</label>
                                <input type="password" id="password" required minlength="8"
                                    class="w-full rounded-lg border border-gray-700 bg-black/40 px-3 py-2 text-sm text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-primary" />
                            </div>
                            <div>
                                <label class="block text-sm font-medium text-gray-200 mb-1">Confirm Password *</label>
                                <input type="password" id="confirmPassword" required minlength="8"
                                    class="w-full rounded-lg border border-gray-700 bg-black/40 px-3 py-2 text-sm text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-primary" />
                            </div>
                        </div>

                        <div class="mt-4">
                            <label class="block text-sm font-medium text-gray-200 mb-1">Contact Number *</label>
                            <input type="tel" id="contactNumber" required
                                class="w-full rounded-lg border border-gray-700 bg-black/40 px-3 py-2 text-sm text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-primary" />
                        </div>

                        <div class="mt-4">
                            <label class="block text-sm font-medium text-gray-200 mb-1">Address *</label>
                            <textarea id="address" required rows="3"
                                class="w-full rounded-lg border border-gray-700 bg-black/40 px-3 py-2 text-sm text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-primary"></textarea>
                        </div>

                        <div class="mt-6 flex items-center justify-between">
                            <a href="${pageContext.request.contextPath}/customer/login.jsp"
                                class="text-sm text-gray-400 hover:text-white hover:underline underline-offset-4">
                                Back to login
                            </a>
                            <button type="submit" id="submitBtn"
                                class="inline-flex justify-center items-center rounded-lg bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary/90 disabled:opacity-60 disabled:cursor-not-allowed transition shadow-lg">
                                Register
                            </button>
                        </div>
                    </form>
                </div>
            </div>

            <jsp:include page="includes/footer.jsp" />

            <script>
                const API_URL = '${pageContext.request.contextPath}';

                async function submitRegister(e) {
                    e.preventDefault();

                    const name = document.getElementById('name').value;
                    const email = document.getElementById('email').value;
                    const password = document.getElementById('password').value;
                    const confirmPassword = document.getElementById('confirmPassword').value;
                    const contactNumber = document.getElementById('contactNumber').value;
                    const address = document.getElementById('address').value;

                    const btn = document.getElementById('submitBtn');
                    const errorEl = document.getElementById('errorMsg');
                    const successEl = document.getElementById('successMsg');

                    errorEl.classList.add('hidden');
                    successEl.classList.add('hidden');

                    if (password !== confirmPassword) {
                        errorEl.innerText = 'Passwords do not match';
                        errorEl.classList.remove('hidden');
                        return;
                    }

                    btn.disabled = true;
                    btn.innerText = 'Registering...';

                    try {
                        const res = await fetch(API_URL + '/auth/register', {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({ name, email, password, contactNumber, address })
                        });

                        let data;
                        try {
                            data = await res.json();
                        } catch (err) {
                            throw new Error("Invalid server response");
                        }

                        if (res.ok && data.success !== false) {
                            successEl.innerText = 'Registration successful! Redirecting to login...';
                            successEl.classList.remove('hidden');
                            setTimeout(() => {
                                window.location.href = '${pageContext.request.contextPath}/customer/login.jsp';
                            }, 2000);
                        } else {
                            errorEl.innerText = data.message || 'Registration failed';
                            errorEl.classList.remove('hidden');
                            btn.disabled = false;
                            btn.innerText = 'Register';
                        }
                    } catch (err) {
                        errorEl.innerText = err.message || 'Network error occurred. Please try again.';
                        errorEl.classList.remove('hidden');
                        btn.disabled = false;
                        btn.innerText = 'Register';
                    }
                }
            </script>
        </body>

        </html>
