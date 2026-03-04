<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% String activePage=(String) request.getAttribute("activePage"); if (activePage==null) activePage="" ; User
            currentUser=(User) session.getAttribute("user"); %>
            <header class="bg-dark text-white">
                <!-- Top Header Bar -->
                <div class="bg-dark/95 border-b border-gray-700/50">
                    <div class="max-w-7xl mx-auto px-6 py-2.5 flex items-center justify-between text-sm">
                        <div class="flex items-center gap-6">
                            <div class="flex items-center gap-2 text-gray-300 hover:text-white transition">
                                <span class="text-base">✉️</span>
                                <span>info@oceanviewrestaurant.com</span>
                            </div>
                            <div class="flex items-center gap-2 text-gray-300 hover:text-white transition">
                                <span class="text-base">📞</span>
                                <span>+1 (234) 567-8900</span>
                            </div>
                        </div>
                        <div class="flex items-center gap-5">
                            <% if (currentUser !=null) { %>
                                <span class="text-gray-300 text-sm">👤 <%= currentUser.getName() %></span>
                                <a href="${pageContext.request.contextPath}/logout"
                                    class="flex items-center gap-1.5 text-gray-300 hover:text-white transition text-sm">
                                    Logout
                                </a>
                                <% } else { %>
                                    <a href="${pageContext.request.contextPath}/customer/login.jsp"
                                        class="flex items-center gap-1.5 text-gray-300 hover:text-white transition text-sm">
                                        <span>👤</span><span>Login</span>
                                    </a>
                                    <a href="${pageContext.request.contextPath}/customer/register.jsp"
                                        class="flex items-center gap-1.5 text-gray-300 hover:text-white transition text-sm">
                                        <span>✏️</span><span>Register</span>
                                    </a>
                                    <% } %>
                        </div>
                    </div>
                </div>

                <!-- Main Navigation Bar -->
                <nav class="bg-dark/95 backdrop-blur-md sticky top-0 z-30 border-b border-gray-700/50 shadow-lg">
                    <div class="max-w-7xl mx-auto px-6 py-4 flex items-center justify-between">
                        <a href="${pageContext.request.contextPath}/customer/home.jsp"
                            class="flex items-center gap-2.5 font-bold text-xl hover:opacity-90 transition">
                            <span class="text-primary text-2xl">🛏️</span>
                            <span class="text-white tracking-wide">OCEAN VIEW</span>
                        </a>
                        <div class="flex items-center gap-8">
                            <a href="${pageContext.request.contextPath}/customer/home.jsp"
                                class="text-sm font-medium transition <%= " home".equals(activePage) ? "text-primary"
                                : "text-gray-300 hover:text-white" %>">Home</a>
                            <a href="${pageContext.request.contextPath}/customer/about.jsp"
                                class="text-sm font-medium transition <%= " about".equals(activePage) ? "text-primary"
                                : "text-gray-300 hover:text-white" %>">About</a>
                            <a href="${pageContext.request.contextPath}/customer/gallery.jsp"
                                class="text-sm font-medium transition <%= " gallery".equals(activePage) ? "text-primary"
                                : "text-gray-300 hover:text-white" %>">Gallery</a>
                            <a href="${pageContext.request.contextPath}/customer/contact.jsp"
                                class="text-sm font-medium transition <%= " contact".equals(activePage) ? "text-primary"
                                : "text-gray-300 hover:text-white" %>">Contact</a>
                            <a href="${pageContext.request.contextPath}/customer/reservations/add.jsp"
                                class="px-5 py-2 bg-primary hover:bg-primary/90 text-white font-semibold text-sm transition shadow-lg">BOOK
                                NOW</a>
                        </div>
                    </div>
                </nav>
            </header>
