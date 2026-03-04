<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <footer class="bg-[#050608] text-gray-300 pt-16 border-t border-gray-800">
        <div class="max-w-7xl mx-auto px-6 pb-12">
            <!-- Brand row -->
            <div class="flex flex-col items-center mb-10">
                <div class="flex items-center gap-2 mb-3">
                    <span class="text-red-500 text-3xl">🛏️</span>
                    <span class="text-2xl font-semibold tracking-[0.25em] uppercase text-white">
                        OCEAN VIEW
                    </span>
                </div>
                <p class="text-xs uppercase tracking-[0.3em] text-gray-500">
                    Luxury Resort &amp; Restaurant
                </p>
            </div>

            <!-- Columns -->
            <div class="grid grid-cols-1 md:grid-cols-4 gap-12 mb-10">
                <!-- Company Info -->
                <div>
                    <h3 class="text-sm font-semibold text-gray-400 tracking-widest mb-4">COMPANY INFO</h3>
                    <p class="text-sm leading-relaxed mb-6 text-gray-400">
                        Lorem ipsum dolor sit amet, consectetur adipiscing elit. Suspendisse varius tellus vitae
                        justo blandit ultrices.
                    </p>
                    <h4 class="text-sm font-semibold text-gray-400 tracking-widest mb-3">WE ACCEPT</h4>
                    <div class="flex items-center gap-3">
                        <span
                            class="px-3 py-1 rounded bg-white text-gray-900 text-[11px] font-semibold shadow">VISA</span>
                        <span
                            class="px-3 py-1 rounded bg-white text-gray-900 text-[11px] font-semibold shadow">MasterCard</span>
                        <span
                            class="px-3 py-1 rounded bg-white text-gray-900 text-[11px] font-semibold shadow">AmEx</span>
                    </div>
                </div>

                <!-- Quick Links -->
                <div>
                    <h3 class="text-sm font-semibold text-gray-400 tracking-widest mb-4">QUICK LINKS</h3>
                    <ul class="space-y-2 text-sm">
                        <li><a href="${pageContext.request.contextPath}/customer/home.jsp"
                                class="hover:text-white transition">Home</a></li>
                        <li><a href="${pageContext.request.contextPath}/customer/about.jsp"
                                class="hover:text-white transition">About</a></li>
                        <li><a href="${pageContext.request.contextPath}/customer/rooms.jsp"
                                class="hover:text-white transition">Rooms</a></li>
                        <li><a href="${pageContext.request.contextPath}/customer/contact.jsp"
                                class="hover:text-white transition">Testimonials</a></li>
                        <li><a href="${pageContext.request.contextPath}/customer/gallery.jsp"
                                class="hover:text-white transition">Gallery</a></li>
                        <li><a href="${pageContext.request.contextPath}/customer/contact.jsp"
                                class="hover:text-white transition">Services</a></li>
                        <li><a href="${pageContext.request.contextPath}/customer/contact.jsp"
                                class="hover:text-white transition">Contact</a></li>
                    </ul>
                </div>

                <!-- Rooms -->
                <div>
                    <h3 class="text-sm font-semibold text-gray-400 tracking-widest mb-4">ROOMS</h3>
                    <ul class="space-y-2 text-sm text-gray-400">
                        <li>Single Rooms</li>
                        <li>Double Rooms</li>
                        <li>Studio Rooms</li>
                        <li>King Size Rooms</li>
                        <li>Presidential Suites</li>
                        <li>Luxury Kings Rooms</li>
                    </ul>
                </div>

                <!-- Contact Info -->
                <div>
                    <h3 class="text-sm font-semibold text-gray-400 tracking-widest mb-4">CONTACT INFO</h3>
                    <ul class="space-y-2 text-sm text-gray-400">
                        <li>
                            <span class="font-semibold text-gray-200">Tel:</span>
                            <span class="ml-2">+1 (234) 567-8900</span>
                        </li>
                        <li>
                            <span class="font-semibold text-gray-200">Email:</span>
                            <a href="mailto:info@oceanviewrestaurant.com" class="ml-2 hover:text-white transition">
                                info@oceanviewrestaurant.com
                            </a>
                        </li>
                        <li>
                            <span class="font-semibold text-gray-200">Address:</span>
                            <span class="ml-2">445 Ocean View Road, Coastal City</span>
                        </li>
                    </ul>
                    <!-- Social Icons -->
                    <div class="mt-6 flex items-center gap-4 text-lang">
                        <a href="#" class="hover:text-white transition">📘</a>
                        <a href="#" class="hover:text-white transition">📷</a>
                        <a href="#" class="hover:text-white transition">🐦</a>
                        <a href="#" class="hover:text-white transition">🔗</a>
                    </div>
                </div>
            </div>

            <!-- Bottom Bar -->
            <div
                class="border-t border-gray-800 pt-4 mt-4 flex flex-col md:flex-row items-center justify-between gap-3 text-[11px] text-gray-500">
                <p>
                    Copyright &copy; 2024. Made with <span class="text-red-500">♥</span>. All Rights Reserved. Ocean
                    View Resort.
                </p>
                <div class="flex items-center gap-4">
                    <a href="#" class="hover:text-white transition">Accommodations</a>
                    <a href="#" class="hover:text-white transition">Book Now</a>
                    <a href="#" class="hover:text-white transition">Terms &amp; Conditions</a>
                </div>
            </div>
        </div>
    </footer>
