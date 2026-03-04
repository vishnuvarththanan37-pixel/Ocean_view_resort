<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% User sessionUser=(User) session.getAttribute("user"); if (sessionUser==null ||
            (!"ADMIN".equalsIgnoreCase(sessionUser.getRole().name()) &&
            !"STAFF".equalsIgnoreCase(sessionUser.getRole().name()))) { response.sendRedirect(request.getContextPath()
            + "/admin/login.jsp" ); return; } %>
            <header
                class="h-14 bg-white border-b border-slate-200 flex items-center px-4 gap-4 z-30 sticky top-0 shadow-sm print:hidden">
                <button id="toggle-sidebar"
                    class="p-1.5 rounded-lg hover:bg-slate-100 transition text-slate-500 hover:text-slate-900">
                    <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                            d="M4 6h16M4 12h16M4 18h16" />
                    </svg>
                </button>
                <a href="${pageContext.request.contextPath}/admin/dashboard.jsp"
                    class="flex items-center gap-2 font-bold text-base">
                    <i class="fa-solid fa-hotel text-primary text-lg"></i>
                    <span class="text-slate-900 tracking-wide uppercase text-sm">Ocean View Admin</span>
                </a>
                <div class="flex-1"></div>
                <div class="flex items-center gap-3">
                    <span class="hidden md:block text-xs text-slate-500">Welcome, <span
                            class="text-slate-900 font-semibold">
                            <%= sessionUser.getName() %>
                        </span></span>
                    <span
                        class="inline-flex items-center rounded-full px-2.5 py-0.5 text-[10px] font-bold bg-primary text-white uppercase">
                        <%= sessionUser.getRole().name() %>
                    </span>
                    <button onclick="handleAdminLogout()"
                        class="inline-flex items-center gap-1.5 rounded-lg border border-primary/30 bg-primary/5 px-3 py-1.5 text-xs font-semibold text-primary hover:bg-primary/10 transition">
                        <i class="fa-solid fa-right-from-bracket"></i> Logout
                    </button>
                </div>
            </header>
            <script>
                function handleAdminLogout() {
                    sessionStorage.removeItem('sessionId');
                    fetch('${pageContext.request.contextPath}/api/auth/logout', { method: 'POST' })
                        .then(() => {
                            window.location.href = '${pageContext.request.contextPath}/admin/login.jsp';
                        })
                        .catch(() => {
                            window.location.href = '${pageContext.request.contextPath}/admin/login.jsp';
                        });
                }

                document.getElementById('toggle-sidebar').addEventListener('click', function () {
                    const sidebar = document.getElementById('admin-sidebar');
                    const textElements = sidebar.querySelectorAll('.sidebar-text');
                    const navTitle = document.getElementById('sidebar-nav-title');
                    const userInfo = document.getElementById('sidebar-user-info');

                    if (sidebar.classList.contains('w-60')) {
                        sidebar.classList.replace('w-60', 'w-14');
                        textElements.forEach(el => el.classList.add('hidden'));
                        if (navTitle) navTitle.classList.add('hidden');
                        if (userInfo) userInfo.classList.add('hidden');
                    } else {
                        sidebar.classList.replace('w-14', 'w-60');
                        textElements.forEach(el => el.classList.remove('hidden'));
                        if (navTitle) navTitle.classList.remove('hidden');
                        if (userInfo) userInfo.classList.remove('hidden');
                    }
                });
            </script>
