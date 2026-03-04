<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.User" %>
<%
    String currentNav = (String) request.getAttribute("activeNav");
    if (currentNav == null) currentNav = "dashboard";
    User sessionUser = (User) session.getAttribute("user");
%>
<aside id="admin-sidebar"
    class="bg-white border-r border-slate-200 flex flex-col transition-all duration-300 overflow-y-auto shrink-0 print:hidden w-60 min-h-screen">
    <nav class="flex-1 py-4 px-2 space-y-1 text-sm">
        <p id="sidebar-nav-title" class="text-[10px] uppercase tracking-[0.3em] text-slate-400 px-2 pb-1">
            Navigation</p>

        <a href="${pageContext.request.contextPath}/admin/dashboard.jsp" 
           class="w-full flex items-center gap-3 px-3 py-2.5 rounded-lg transition font-medium 
           <%= "dashboard".equals(currentNav) ? "bg-primary/10 text-primary" : "text-slate-500 hover:bg-slate-100" %>">
            <i class="fa-solid fa-chart-line w-4 text-center shrink-0 text-sm"></i>
            <span>Dashboard</span>
        </a>

        <a href="${pageContext.request.contextPath}/admin/reservations.jsp"
           class="w-full flex items-center gap-3 px-3 py-2.5 rounded-lg transition font-medium 
           <%= "reservations".equals(currentNav) ? "bg-primary/10 text-primary" : "text-slate-500 hover:bg-slate-100" %>">
            <i class="fa-solid fa-calendar-check w-4 text-center shrink-0 text-sm"></i>
            <span class="sidebar-text">Reservations</span>
        </a>

        <a href="${pageContext.request.contextPath}/admin/rooms.jsp"
           class="w-full flex items-center gap-3 px-3 py-2.5 rounded-lg transition font-medium 
           <%= "rooms".equals(currentNav) ? "bg-primary/10 text-primary" : "text-slate-500 hover:bg-slate-100" %>">
            <i class="fa-solid fa-bed w-4 text-center shrink-0 text-sm"></i>
            <span class="sidebar-text">Manage Rooms</span>
        </a>

        <a href="${pageContext.request.contextPath}/admin/room-types.jsp"
           class="w-full flex items-center gap-3 px-3 py-2.5 rounded-lg transition font-medium 
           <%= "room-types".equals(currentNav) ? "bg-primary/10 text-primary" : "text-slate-500 hover:bg-slate-100" %>">
            <i class="fa-solid fa-tags w-4 text-center shrink-0 text-sm"></i>
            <span class="sidebar-text">Room Types</span>
        </a>

        <a href="${pageContext.request.contextPath}/admin/users.jsp"
           class="w-full flex items-center gap-3 px-3 py-2.5 rounded-lg transition font-medium 
           <%= "users".equals(currentNav) ? "bg-primary/10 text-primary" : "text-slate-500 hover:bg-slate-100" %>">
            <i class="fa-solid fa-users w-4 text-center shrink-0 text-sm"></i>
            <span class="sidebar-text">Manage Users</span>
        </a>

        <a href="${pageContext.request.contextPath}/admin/billing.jsp"
           class="w-full flex items-center gap-3 px-3 py-2.5 rounded-lg transition font-medium 
           <%= "billing".equals(currentNav) ? "bg-primary/10 text-primary" : "text-slate-500 hover:bg-slate-100" %>">
            <i class="fa-solid fa-file-invoice-dollar w-4 text-center shrink-0 text-sm"></i>
            <span class="sidebar-text">Billing</span>
        </a>

        <div class="border-t border-slate-200 my-2"></div>
        
        <a href="${pageContext.request.contextPath}/admin/help.jsp"
           class="w-full flex items-center gap-3 px-3 py-2.5 rounded-lg transition font-medium 
           <%= "help".equals(currentNav) ? "bg-primary/10 text-primary" : "text-slate-500 hover:bg-slate-100" %>">
            <i class="fa-solid fa-circle-question w-4 text-center shrink-0 text-sm"></i>
            <span class="sidebar-text">Help</span>
        </a>
    </nav>

    <div id="sidebar-user-info" class="p-4 border-t border-slate-200 text-xs text-slate-500">
        <p class="font-semibold text-slate-900 truncate">
            <%= sessionUser != null ? sessionUser.getName() : "" %>
        </p>
        <p class="truncate">
            <%= sessionUser != null ? sessionUser.getEmail() : "" %>
        </p>
    </div>
</aside>