<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% User sessionUser=(User) session.getAttribute("user"); if (sessionUser !=null) { if
            ("ADMIN".equalsIgnoreCase(sessionUser.getRole().name()) || "STAFF"
            .equalsIgnoreCase(sessionUser.getRole().name())) { response.sendRedirect(request.getContextPath()
            + "/admin/dashboard.jsp" ); return; } else { response.sendRedirect(request.getContextPath()
            + "/customer/home.jsp" ); return; } } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>Admin Login - Ocean View Resort</title>
                <!-- Tailwind via CDN for styling purposes, matching the React app setup -->
                <script src="https://cdn.tailwindcss.com"></script>
                <script>
                    tailwind.config = {
                        theme: {
                            extend: {
                                colors: {
                                    primary: '#0ea5e9', // Matches Tailwind sky-500 used in React app
                                }
                            }
                        }
                    }
                </script>
            </head>

            <body>
                <div class="min-h-screen bg-slate-50 flex items-center justify-center px-4">
                    <!-- Background decorative elements -->
                    <div class="pointer-events-none fixed inset-0 overflow-hidden">
                        <div class="absolute -top-40 -left-40 w-80 h-80 rounded-full bg-primary/10 blur-3xl"></div>
                        <div class="absolute bottom-0 right-0 w-72 h-72 rounded-full bg-sky-400/10 blur-3xl"></div>
                    </div>

                    <div class="relative w-full max-w-md">
                        <!-- Brand Info -->
                        <div class="text-center mb-8">
                            <div class="inline-flex items-center gap-2 mb-2">
                                <span class="text-primary text-3xl">�?�</span>
                                <span class="text-slate-900 text-xl font-semibold tracking-[0.25em] uppercase">Ocean
                                    View</span>
                            </div>
                            <p class="text-[10px] uppercase tracking-[0.35em] text-slate-500">Admin Control Panel</p>
                        </div>

                        <!-- Login Box -->
                        <div class="bg-white border border-slate-200 rounded-2xl p-8 shadow-xl">
                            <div class="flex items-center justify-between mb-6">
                                <div>
                                    <h2 class="text-lg font-semibold text-slate-900">Sign in to Admin</h2>
                                    <p class="text-xs text-slate-500 mt-1">Use your administrator credentials</p>
                                </div>
                                <span
                                    class="inline-flex items-center rounded-full px-3 py-1 text-[10px] font-semibold bg-primary/10 text-primary border border-primary/40 uppercase tracking-widest">Admin</span>
                            </div>

                            <!-- Error Message -->
                            <div id="error-message"
                                class="hidden mb-5 rounded-lg bg-primary/5 border border-primary/20 p-3 text-xs text-primary flex items-center gap-2">
                                <span>⚠�?</span>
                                <span id="error-text"></span>
                            </div>

                            <!-- Login Form -->
                            <form id="admin-login-form" class="space-y-4">
                                <div>
                                    <label for="email"
                                        class="block text-[11px] font-semibold uppercase tracking-[0.2em] text-slate-500 mb-1.5">Email</label>
                                    <input type="email" id="email" name="email" required
                                        placeholder="admin@oceanview.com"
                                        class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-primary/60 transition" />
                                </div>
                                <div>
                                    <label for="password"
                                        class="block text-[11px] font-semibold uppercase tracking-[0.2em] text-slate-500 mb-1.5">Password</label>
                                    <input type="password" id="password" name="password" required minlength="4"
                                        placeholder="••••••••"
                                        class="w-full rounded-lg border border-slate-300 bg-white px-3 py-2.5 text-sm text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-primary/60 transition" />
                                </div>
                                <button type="submit" id="submit-btn"
                                    class="w-full inline-flex justify-center items-center gap-2 rounded-lg bg-primary px-4 py-2.5 text-sm font-semibold text-white hover:bg-primary/90 disabled:opacity-60 disabled:cursor-not-allowed transition shadow-md mt-1">
                                    Sign In
                                </button>
                            </form>

                            <p class="mt-5 text-[11px] text-slate-500 text-center leading-relaxed">This portal is
                                restricted to authorized Ocean View administration staff.</p>
                        </div>

                        <p class="text-center text-[10px] text-slate-500 mt-5 tracking-[0.25em] uppercase">Ocean View
                            Resort • Admin Management System</p>
                    </div>
                </div>

                <!-- Auth Script -->
                <script>
                    const API_URL = '${pageContext.request.contextPath}';

                    document.getElementById('admin-login-form').addEventListener('submit', async function (e) {
                        e.preventDefault();

                        const btn = document.getElementById('submit-btn');
                        const errorMsgEl = document.getElementById('error-message');
                        const errorTextEl = document.getElementById('error-text');

                        const email = document.getElementById('email').value;
                        const password = document.getElementById('password').value;

                        // Start Loading
                        btn.disabled = true;
                        btn.innerText = 'Signing in...';
                        errorMsgEl.classList.add('hidden');

                        try {
                            const response = await fetch(API_URL + '/auth/login', {
                                method: 'POST',
                                headers: { 'Content-Type': 'application/json' },
                                body: JSON.stringify({ email, password })
                            });

                            const data = await response.json();

                            if (!response.ok || data.success === false) {
                                throw new Error(data.message || 'Login failed');
                            }

                            // Check role
                            const user = data.user;
                            if (user && (user.role.toUpperCase() === 'ADMIN' || user.role.toUpperCase() === 'STAFF')) {
                                if (data.sessionId) sessionStorage.setItem('sessionId', data.sessionId);

                                window.location.href = '${pageContext.request.contextPath}/admin/dashboard.jsp';
                            } else {
                                await fetch(API_URL + '/auth/logout', { method: 'POST' });
                                throw new Error('Access denied. Administrator privileges required.');
                            }

                        } catch (error) {
                            errorTextEl.innerText = error.message;
                            errorMsgEl.classList.remove('hidden');

                            btn.disabled = false;
                            btn.innerText = 'Sign In';
                        }
                    });
                </script>
            </body>

            </html>

