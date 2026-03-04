<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <% // If already logged in, redirect`nif (session.getAttribute("user") !=null) {
        response.sendRedirect(request.getContextPath() + "/customer/dashboard/index.jsp" ); return; } %>
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <title>Customer Login - OceanView</title>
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
                    class="w-full max-w-md bg-black/40 border border-gray-700/70 rounded-2xl shadow-2xl p-8 backdrop-blur-md">
                    <div class="text-center mb-8">
                        <div class="inline-flex items-center gap-2 mb-2">
                            <span class="text-primary text-3xl">????</span>
                            <span class="text-xl font-semibold tracking-[0.25em] uppercase">Ocean View</span>
                        </div>
                        <p class="text-xs uppercase tracking-[0.3em] text-gray-400">
                            Customer Portal Login
                        </p>
                    </div>

                    <form id="loginForm" onsubmit="submitLogin(event)">
                        <div id="errorMsg"
                            class="hidden mb-4 rounded-md bg-primary/10 border border-primary/40 p-3 text-sm text-red-300">
                        </div>

                        <div class="mb-4">
                            <label class="block text-sm font-medium text-gray-200 mb-1">Email</label>
                            <input type="email" id="email" required placeholder="you@example.com"
                                class="w-full rounded-lg border border-gray-700 bg-black/40 px-3 py-2 text-sm text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-primary" />
                        </div>

                        <div class="mb-6">
                            <label class="block text-sm font-medium text-gray-200 mb-1">Password</label>
                            <input type="password" id="password" required minlength="8"
                                placeholder="Enter your password"
                                class="w-full rounded-lg border border-gray-700 bg-black/40 px-3 py-2 text-sm text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-primary" />
                        </div>

                        <button type="submit" id="submitBtn"
                            class="w-full inline-flex justify-center items-center rounded-lg bg-primary px-4 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 disabled:opacity-60 disabled:cursor-not-allowed transition shadow-lg">
                            Login
                        </button>
                    </form>

                    <div class="mt-6 text-center text-sm text-gray-400">
                        <p>
                            Don't have an account?
                            <a href="${pageContext.request.contextPath}/customer/register.jsp"
                                class="text-primary hover:text-primary/80 font-semibold">Register here</a>
                        </p>
                        <p class="mt-1">
                            <a href="#" class="text-gray-400 hover:text-white underline-offset-4 hover:underline">
                                Need help with your account?
                            </a>
                        </p>
                    </div>
                </div>
            </div>

            <jsp:include page="includes/footer.jsp" />

            <script>
                const API_URL = '${pageContext.request.contextPath}';

                async function submitLogin(e) {
                    e.preventDefault();
                    const email = document.getElementById('email').value;
                    const password = document.getElementById('password').value;
                    const btn = document.getElementById('submitBtn');
                    const errorEl = document.getElementById('errorMsg');

                    btn.disabled = true;
                    btn.innerText = 'Logging in...';
                    errorEl.classList.add('hidden');

                    try {
                        const res = await fetch(API_URL + '/auth/login', {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({ email, password })
                        });

                        let data;
                        try {
                            data = await res.json();
                        } catch (err) {
                            throw new Error("Invalid server response");
                        }

                        if (res.ok && data.success !== false) {
                            // Assuming success, backend session is set up. We redirect to Dashboard
                            window.location.href = '${pageContext.request.contextPath}/customer/dashboard/index.jsp';
                        } else {
                            errorEl.innerText = data.message || 'Login failed Check your credentials.';
                            errorEl.classList.remove('hidden');
                        }
                    } catch (err) {
                        errorEl.innerText = err.message || 'Network error occurred. Please try again.';
                        errorEl.classList.remove('hidden');
                    } finally {
                        btn.disabled = false;
                        btn.innerText = 'Login';
                    }
                }
            </script>
        </body>

        </html>
