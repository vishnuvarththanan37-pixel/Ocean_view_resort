<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% User currentUser=(User) session.getAttribute("user"); if (currentUser==null) {
            response.sendRedirect(request.getContextPath() + "/customer/login.jsp" ); return; } %>
            <header class="bg-white border-b border-slate-200 shadow-sm">
                <div class="w-full px-6 py-4 flex items-center justify-between">
                    <div class="flex items-center gap-3">
                        <a href="${pageContext.request.contextPath}/customer/home.jsp"
                            class="flex items-center gap-2 hover:opacity-90 transition">
                            <i class="fa-solid fa-hotel text-primary text-xl"></i>
                            <span class="font-semibold tracking-[0.25em] uppercase text-sm text-slate-900">Ocean
                                View</span>
                        </a>
                        <span
                            class="text-[10px] uppercase tracking-[0.35em] px-3 py-1 rounded-full border border-slate-300 bg-slate-100 text-slate-600">
                            Customer Dashboard
                        </span>
                    </div>
                    <div class="flex items-center gap-4 text-xs md:text-sm text-slate-600">
                        <div class="hidden md:block">
                            <span class="text-slate-500">Welcome,</span>
                            <span class="font-semibold text-slate-900 ml-1">
                                <%= currentUser.getName() %>
                            </span>
                            <span
                                class="ml-2 inline-flex items-center rounded-full px-2 py-0.5 text-[10px] font-semibold text-white bg-primary">
                                <%= currentUser.getRole().toUpperCase() %>
                            </span>
                        </div>
                        <a href="${pageContext.request.contextPath}/customer/home.jsp"
                            class="flex items-center gap-1.5 hover:text-slate-900 transition flex items-center">
                            <i class="fa-solid fa-house text-xs"></i> Home
                        </a>
                        <a href="${pageContext.request.contextPath}/logout"
                            class="inline-flex flex items-center gap-1.5 rounded-lg bg-primary px-3 py-1 text-xs font-semibold text-white hover:bg-primary/90 transition shadow">
                            <i class="fa-solid fa-right-from-bracket"></i> Logout
                        </a>
                    </div>
                </div>
            </header>
