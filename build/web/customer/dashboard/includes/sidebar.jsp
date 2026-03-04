<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% String activeNav=(String) request.getAttribute("activeNav"); if (activeNav==null) activeNav="overview" ; User
            sessionUser=(User) session.getAttribute("user"); %>
            <aside
                class="hidden md:flex w-64 flex-col gap-4 bg-white border border-slate-200 rounded-2xl p-5 shadow-sm h-full min-h-[500px]">
                <div class="mb-2">
                    <p class="text-xs uppercase tracking-[0.3em] text-slate-500 mb-3">Navigation</p>
                    <nav class="space-y-1 text-sm flex flex-col">
                        <a href="${pageContext.request.contextPath}/customer/dashboard/index.jsp"
                            class="w-full flex items-center gap-3 text-left px-3 py-2.5 rounded-lg transition font-medium <%= "
                            overview".equals(activeNav) ? "bg-primary/10 text-primary font-semibold"
                            : "text-slate-700 hover:bg-slate-100" %>">
                            <i class="fa-solid fa-chart-pie w-4 text-center"></i>
                            Overview
                        </a>
                        <a href="${pageContext.request.contextPath}/customer/dashboard/reservations.jsp"
                            class="w-full flex items-center gap-3 text-left px-3 py-2.5 rounded-lg transition font-medium <%= "
                            reservations".equals(activeNav) ? "bg-primary/10 text-primary font-semibold"
                            : "text-slate-700 hover:bg-slate-100" %>">
                            <i class="fa-solid fa-list-check w-4 text-center"></i>
                            My Reservations
                        </a>
                        <a href="${pageContext.request.contextPath}/customer/reservations/add.jsp"
                            class="w-full flex items-center gap-3 text-left px-3 py-2.5 rounded-lg transition font-medium text-slate-700 hover:bg-slate-100">
                            <i class="fa-solid fa-calendar-plus w-4 text-center"></i>
                            Book a Room
                        </a>
                        <a href="${pageContext.request.contextPath}/customer/dashboard/profile.jsp"
                            class="w-full flex items-center gap-3 text-left px-3 py-2.5 rounded-lg transition font-medium <%= "
                            profile".equals(activeNav) ? "bg-primary/10 text-primary font-semibold"
                            : "text-slate-700 hover:bg-slate-100" %>">
                            <i class="fa-solid fa-circle-user w-4 text-center"></i>
                            My Profile
                        </a>
                    </nav>
                </div>
                <% if (sessionUser !=null) { %>
                    <div class="mt-auto text-xs text-slate-500 pt-8">
                        <p class="font-semibold text-slate-700 mb-1">Account</p>
                        <p>Email: <span class="text-slate-700">
                                <%= sessionUser.getEmail() %>
                            </span></p>
                    </div>
                    <% } %>
            </aside>
