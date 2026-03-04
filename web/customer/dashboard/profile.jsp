<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activeNav", "profile" ); User currentUser=(User) session.getAttribute("user"); if
            (currentUser==null) { response.sendRedirect(request.getContextPath() + "/customer/login.jsp" ); return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>My Profile - OceanView</title>
                <jsp:include page="includes/head.jsp" />
            </head>

            <body class="bg-slate-50 text-slate-900 flex flex-col min-h-screen">
                <jsp:include page="includes/header.jsp" />

                <main class="flex-1 w-full max-w-7xl mx-auto px-6 py-8 flex gap-8">
                    <!-- Sidebar -->
                    <jsp:include page="includes/sidebar.jsp" />

                    <!-- Content -->
                    <section class="flex-1">
                        <div class="text-slate-900 max-w-lg mx-auto space-y-6">
                            <div>
                                <h2 class="text-xl font-bold">My Profile</h2>
                                <p class="text-xs text-slate-500 mt-1">Dashboard › Profile</p>
                            </div>

                            <div class="bg-white border border-slate-200 rounded-2xl p-6 shadow-sm">
                                <!-- Avatar -->
                                <div class="flex items-center gap-4 mb-6">
                                    <div
                                        class="w-16 h-16 rounded-full bg-primary/10 flex items-center justify-center text-3xl font-bold text-primary">
                                        <%= currentUser.getName() !=null && !currentUser.getName().isEmpty() ?
                                            currentUser.getName().substring(0, 1).toUpperCase() : "?" %>
                                    </div>
                                    <div>
                                        <p class="text-lg font-bold text-slate-900">
                                            <%= currentUser.getName() %>
                                                
                                        </p>
                                        <p class="text-sm text-slate-500">
                                            <%= currentUser.getEmail() %>
                                        </p>
                                        <span
                                            class="inline-flex items-center rounded-full px-2.5 py-0.5 text-[10px] font-bold bg-primary text-white mt-1 uppercase">
                                            <%= currentUser.getRole().name() %>
                                        </span>
                                    </div>
                                </div>

                                <div class="border-t border-slate-200 pt-5 space-y-4">
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">First
                                            Name</label>
                                        <div
                                            class="rounded-lg border border-slate-200 bg-slate-50 px-3 py-2.5 text-sm text-slate-700">
                                            <%= currentUser.getName() %>
                                        </div>
                                    </div>
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Last
                                            Name</label>
                                        <div
                                            class="rounded-lg border border-slate-200 bg-slate-50 px-3 py-2.5 text-sm text-slate-700">
                                            
                                        </div>
                                    </div>
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Email
                                            Address</label>
                                        <div
                                            class="rounded-lg border border-slate-200 bg-slate-50 px-3 py-2.5 text-sm text-slate-700">
                                            <%= currentUser.getEmail() %>
                                        </div>
                                    </div>
                                    <div>
                                        <label
                                            class="block text-xs font-semibold uppercase tracking-wider text-slate-500 mb-1.5">Role</label>
                                        <div
                                            class="rounded-lg border border-slate-200 bg-slate-50 px-3 py-2.5 text-sm text-slate-700 capitalize">
                                            <%= currentUser.getRole().name() %>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <div
                                class="bg-white border border-slate-200 rounded-2xl p-5 shadow-sm flex flex-wrap gap-3">
                                <a href="${pageContext.request.contextPath}/customer/reservations/add.jsp"
                                    class="inline-flex items-center gap-2 rounded-lg bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary/90 transition shadow">
                                    ?? Book a Room
                                </a>
                                <a href="${pageContext.request.contextPath}/customer/dashboard/reservations.jsp"
                                    class="inline-flex items-center gap-2 rounded-lg border border-slate-200 bg-white px-4 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50 transition">
                                    ?? My Reservations
                                </a>
                                <button onclick="handleLogout()"
                                    class="inline-flex items-center gap-2 rounded-lg border border-red-200 bg-red-50 px-4 py-2 text-sm font-semibold text-red-600 hover:bg-red-100 transition ml-auto">
                                    Logout
                                </button>
                            </div>
                        </div>
                    </section>
                </main>

                <script>
                    function handleLogout() {
                        sessionStorage.removeItem('sessionId');
                        window.location.href = '${pageContext.request.contextPath}/api/auth/logout';
                    }
                </script>
            </body>

            </html>
