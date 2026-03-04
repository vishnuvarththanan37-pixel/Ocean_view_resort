<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="model.User" %>
        <% request.setAttribute("activePage", "home" ); User currentUser=(User) session.getAttribute("user"); %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <title>Home - OceanView Resort</title>
                <jsp:include page="includes/head.jsp" />
            </head>

            <body class="bg-gray-50 min-h-screen">
                <jsp:include page="includes/header.jsp" />

                <!-- ── Hero Banner ───────────────────────────────────────────── -->
                <section class="relative min-h-[85vh] flex items-center justify-center overflow-hidden">
                    <!-- Background Image with Dark Overlay -->
                    <div class="absolute inset-0">
                        <div class="absolute inset-0 bg-cover bg-center bg-no-repeat"
                            style="background-image: url('${pageContext.request.contextPath}/images/beautiful-luxury-outdoor-swimming-pool-hotel-resort.jpg')">
                        </div>
                        <div class="absolute inset-0 bg-gradient-to-br from-dark/80 via-dark/70 to-dark/80"></div>
                    </div>

                    <!-- Content -->
                    <div class="relative z-10 max-w-7xl mx-auto px-6 py-20 text-center">
                        <h1 class="text-8xl md:text-9xl lg:text-[12rem] font-bold mb-16 drop-shadow-2xl leading-[0.9]">
                            <span class="text-white block mb-2">RESTAURANT</span>
                            <span class="text-primary block">OCEAN VIEW</span>
                        </h1>

                        <!-- CTA Buttons -->
                        <div class="flex gap-5 justify-center flex-wrap mb-20">
                            <a href="${pageContext.request.contextPath}/customer/rooms.jsp"
                                class="px-10 py-4 bg-primary hover:bg-primary/90 text-white font-semibold text-base transition-all duration-300 flex items-center gap-2.5 shadow-xl hover:shadow-2xl hover:scale-105">
                                <span class="text-lg">📋</span>
                                <span>EXPLORE OUR ROOMS</span>
                            </a>
                            <% if (currentUser !=null) { %>
                                <a href="${pageContext.request.contextPath}/admin/reservations/add.jsp"
                                    class="px-10 py-4 bg-white hover:bg-gray-50 text-gray-900 font-semibold text-base transition-all duration-300 flex items-center gap-2.5 shadow-xl hover:shadow-2xl hover:scale-105">
                                    <span class="text-lg">📋</span>
                                    <span>BOOK A TABLE NOW</span>
                                </a>
                                <% } else { %>
                                    <a href="${pageContext.request.contextPath}/customer/register.jsp"
                                        class="px-10 py-4 bg-white hover:bg-gray-50 text-gray-900 font-semibold text-base transition-all duration-300 flex items-center gap-2.5 shadow-xl hover:shadow-2xl hover:scale-105">
                                        <span class="text-lg">📋</span>
                                        <span>BOOK A TABLE NOW</span>
                                    </a>
                                    <% } %>
                        </div>

                        <!-- Slider Indicator -->
                        <div class="absolute right-12 top-1/2 -translate-y-1/2 flex flex-col gap-3 hidden md:flex">
                            <div class="w-2.5 h-2.5 rounded-full bg-white/50"></div>
                            <div class="w-2.5 h-2.5 rounded-full bg-primary shadow-lg"></div>
                            <div class="w-2.5 h-2.5 rounded-full bg-white/50"></div>
                        </div>
                    </div>
                </section>

                <!-- ── About Us Section ──────────────────────────────────────── -->
                <section class="bg-white py-20">
                    <div class="max-w-7xl mx-auto px-6">
                        <!-- Header -->
                        <div class="text-center mb-16">
                            <h2 class="text-6xl md:text-7xl font-bold mb-6">
                                <span class="text-gray-800">ABOUT</span>
                                <span class="text-primary"> US</span>
                            </h2>
                            <p class="text-lg text-gray-500 max-w-3xl mx-auto leading-relaxed">
                                Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec ex neque, sodales
                                accumsan sapien et, auctor vulputate quam donec vitae consectetur turpis
                            </p>
                        </div>

                        <!-- Main Content -->
                        <div class="grid grid-cols-1 lg:grid-cols-2 gap-12 items-center">
                            <!-- Left Side – Text -->
                            <div>
                                <h3 class="text-4xl md:text-5xl font-bold text-gray-800 mb-6">
                                    FINEST AND LUXURIOUS RESTAURANT IN THE TOWN
                                </h3>
                                <p class="text-gray-600 leading-relaxed mb-4">
                                    Lorem ipsum dolor sit amet, consectetur adipiscing elit. Pellentesque varius iaculis
                                    gravida. Nunc vel maximus libero. Quisque ligula nisi, hendrerit et scelerisque et,
                                    scelerisque vitae magna. Integer sollicitudin, ex auctor iaculis tempor, mauris odio
                                    accumsan odio.
                                </p>
                                <p class="text-gray-600 leading-relaxed mb-8">
                                    Lorem ipsum dolor sit amet, consectetur adipiscing elit. Pellentesque varius iaculis
                                    gravida. Nunc vel maximus libero. Quisque ligula nisi, hendrerit et scelerisque et,
                                    scelerisque vitae magna. Integer sollicitudin, ex auctor iaculis tempor, mauris odio
                                    accumsan odio.
                                </p>
                                <a href="${pageContext.request.contextPath}/customer/about.jsp"
                                    class="inline-block px-8 py-3 bg-primary hover:bg-primary/90 text-white font-semibold rounded-lg transition-all duration-300 shadow-lg hover:shadow-xl">
                                    KNOW MORE ABOUT US &gt;&gt;
                                </a>
                            </div>

                            <!-- Right Side – Image Grid -->
                            <div class="grid grid-cols-2 gap-4">
                                <div
                                    class="aspect-square rounded-lg overflow-hidden shadow-lg hover:scale-105 transition-transform duration-300">
                                    <img src="${pageContext.request.contextPath}/images/2419.jpg"
                                        alt="Luxury Resort Pool" class="w-full h-full object-cover" />
                                </div>
                                <div
                                    class="aspect-square rounded-lg overflow-hidden shadow-lg hover:scale-105 transition-transform duration-300">
                                    <img src="${pageContext.request.contextPath}/images/3970.jpg"
                                        alt="Resort Swimming Pool" class="w-full h-full object-cover" />
                                </div>
                                <div
                                    class="aspect-square rounded-lg overflow-hidden shadow-lg hover:scale-105 transition-transform duration-300">
                                    <img src="${pageContext.request.contextPath}/images/3972.jpg"
                                        alt="Tropical Resort Pool" class="w-full h-full object-cover" />
                                </div>
                                <div
                                    class="aspect-square rounded-lg overflow-hidden shadow-lg hover:scale-105 transition-transform duration-300">
                                    <img src="${pageContext.request.contextPath}/images/4856.jpg"
                                        alt="Luxury Resort Bungalows" class="w-full h-full object-cover" />
                                </div>
                            </div>
                        </div>
                    </div>
                </section>

                <!-- ── Explore Rooms Section ─────────────────────────────────── -->
                <section class="bg-gray-50 py-20">
                    <div class="max-w-7xl mx-auto px-6">
                        <!-- Header -->
                        <div class="text-center mb-12">
                            <h2 class="text-6xl md:text-7xl font-bold mb-6">
                                <span class="text-gray-800">EXPLORE</span>
                                <span class="text-primary"> ROOMS</span>
                            </h2>
                            <p class="text-lg text-gray-500 max-w-3xl mx-auto leading-relaxed">
                                Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec ex neque, sodales
                                accumsan sapien et, auctor vulputate quam donec vitae consectetur turpis
                            </p>
                        </div>

                        <!-- Room Cards -->
                        <div class="grid grid-cols-1 md:grid-cols-3 gap-8 mb-12">
                            <!-- Room 1 -->
                            <div
                                class="bg-white rounded-lg shadow-lg overflow-hidden hover:shadow-xl transition-shadow duration-300">
                                <div class="aspect-video overflow-hidden">
                                    <img src="${pageContext.request.contextPath}/images/2150497261.jpg"
                                        alt="Super Deluxe Room" class="w-full h-full object-cover" />
                                </div>
                                <div class="p-6">
                                    <div class="flex items-center justify-between mb-3">
                                        <h3 class="text-xl font-bold text-gray-800">SUPER DELUXE</h3>
                                        <div class="flex items-center gap-2">
                                            <span class="text-primary font-semibold">LKR 1200/Night</span>
                                            <div class="flex text-primary">★★★★★</div>
                                        </div>
                                    </div>
                                    <div class="flex items-center gap-4 mb-4 text-sm text-gray-600">
                                        <div class="flex items-center gap-1"><span>🛏️</span><span>3 Bedrooms</span>
                                        </div>
                                        <div class="flex items-center gap-1"><span>📶</span><span>Wifi</span></div>
                                    </div>
                                    <p class="text-gray-500 text-sm mb-6 leading-relaxed">
                                        Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vestibulum orci nulla,
                                        fermentum in faucibus a, interdum eu nibh.
                                    </p>
                                    <div class="flex gap-3">
                                        <button
                                            class="flex-1 px-4 py-2 bg-gray-800 hover:bg-gray-900 text-white font-semibold rounded-lg transition">VIEW
                                            DETAILS</button>
                                        <button
                                            class="flex-1 px-4 py-2 bg-primary hover:bg-primary/90 text-white font-semibold rounded-lg transition">BOOK
                                            NOW</button>
                                    </div>
                                </div>
                            </div>

                            <!-- Room 2 -->
                            <div
                                class="bg-white rounded-lg shadow-lg overflow-hidden hover:shadow-xl transition-shadow duration-300">
                                <div class="aspect-video overflow-hidden">
                                    <img src="${pageContext.request.contextPath}/images/2150497265.jpg"
                                        alt="Junior Suite Room" class="w-full h-full object-cover" />
                                </div>
                                <div class="p-6">
                                    <div class="flex items-center justify-between mb-3">
                                        <h3 class="text-xl font-bold text-gray-800">JUNIOR SUITE</h3>
                                        <div class="flex items-center gap-2">
                                            <span class="text-primary font-semibold">LKR 1200/Night</span>
                                            <div class="flex text-primary">★★★★★</div>
                                        </div>
                                    </div>
                                    <div class="flex items-center gap-4 mb-4 text-sm text-gray-600">
                                        <div class="flex items-center gap-1"><span>🛏️</span><span>3 Bedrooms</span>
                                        </div>
                                        <div class="flex items-center gap-1"><span>📶</span><span>Wifi</span></div>
                                    </div>
                                    <p class="text-gray-500 text-sm mb-6 leading-relaxed">
                                        Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vestibulum orci nulla,
                                        fermentum in faucibus a, interdum eu nibh.
                                    </p>
                                    <div class="flex gap-3">
                                        <button
                                            class="flex-1 px-4 py-2 bg-gray-800 hover:bg-gray-900 text-white font-semibold rounded-lg transition">VIEW
                                            DETAILS</button>
                                        <button
                                            class="flex-1 px-4 py-2 bg-primary hover:bg-primary/90 text-white font-semibold rounded-lg transition">BOOK
                                            NOW</button>
                                    </div>
                                </div>
                            </div>

                            <!-- Room 3 -->
                            <div
                                class="bg-white rounded-lg shadow-lg overflow-hidden hover:shadow-xl transition-shadow duration-300">
                                <div class="aspect-video overflow-hidden">
                                    <img src="${pageContext.request.contextPath}/images/2150497284.jpg"
                                        alt="Executive Suite Room" class="w-full h-full object-cover" />
                                </div>
                                <div class="p-6">
                                    <div class="flex items-center justify-between mb-3">
                                        <h3 class="text-xl font-bold text-gray-800">EXECUTIVE SUITE</h3>
                                        <div class="flex items-center gap-2">
                                            <span class="text-primary font-semibold">LKR 1200/Night</span>
                                            <div class="flex text-primary">★★★★★</div>
                                        </div>
                                    </div>
                                    <div class="flex items-center gap-4 mb-4 text-sm text-gray-600">
                                        <div class="flex items-center gap-1"><span>🛏️</span><span>3 Bedrooms</span>
                                        </div>
                                        <div class="flex items-center gap-1"><span>📶</span><span>Wifi</span></div>
                                    </div>
                                    <p class="text-gray-500 text-sm mb-6 leading-relaxed">
                                        Lorem ipsum dolor sit amet, consectetur adipiscing elit. Vestibulum orci nulla,
                                        fermentum in faucibus a, interdum eu nibh.
                                    </p>
                                    <div class="flex gap-3">
                                        <button
                                            class="flex-1 px-4 py-2 bg-gray-800 hover:bg-gray-900 text-white font-semibold rounded-lg transition">VIEW
                                            DETAILS</button>
                                        <button
                                            class="flex-1 px-4 py-2 bg-primary hover:bg-primary/90 text-white font-semibold rounded-lg transition">BOOK
                                            NOW</button>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Explore All Rooms -->
                        <div class="text-center">
                            <a href="${pageContext.request.contextPath}/customer/rooms.jsp"
                                class="inline-block px-8 py-3 bg-gray-800 hover:bg-gray-900 text-white font-semibold rounded-lg transition shadow-lg">
                                EXPLORE ALL ROOMS &gt;&gt;
                            </a>
                        </div>
                    </div>
                </section>

                <!-- ── Reviews Section ───────────────────────────────────────── -->
                <section class="relative py-20 bg-fixed bg-center bg-cover"
                    style="background-image: url('${pageContext.request.contextPath}/images/2419.jpg')">
                    <div class="absolute inset-0 bg-black/70"></div>

                    <div class="relative max-w-7xl mx-auto px-6">
                        <!-- Header -->
                        <div class="text-center mb-12">
                            <h2 class="text-6xl md:text-7xl font-bold mb-6">
                                <span class="text-white">EXPLORE</span>
                                <span class="text-primary"> REVIEWS</span>
                            </h2>
                            <p class="text-lg text-gray-200 max-w-3xl mx-auto leading-relaxed">
                                Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec ex neque, sodales
                                accumsan
                                sapien et, auctor vulputate quam donec vitae consectetur turpis
                            </p>
                        </div>

                        <!-- Reviews Cards -->
                        <div class="grid grid-cols-1 md:grid-cols-2 gap-8 mb-10">
                            <!-- Review 1 -->
                            <div class="bg-white rounded-xl shadow-xl p-8 flex flex-col md:flex-row items-center gap-6">
                                <img src="${pageContext.request.contextPath}/images/2150497261.jpg"
                                    alt="Guest Ketty Perry"
                                    class="w-24 h-24 rounded-full object-cover border-4 border-white shadow-md" />
                                <div class="flex-1 text-left">
                                    <p class="text-gray-600 leading-relaxed mb-4">
                                        Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed euismod tortor
                                        vitae nisi
                                        pharetra egestas. Sed egestas sapien libero.
                                    </p>
                                    <div class="flex items-center justify-between">
                                        <div>
                                            <p class="font-bold text-primary uppercase tracking-wide">KETTY PERRY</p>
                                            <p class="text-sm text-gray-500">Australia</p>
                                        </div>
                                        <div class="text-3xl text-primary">&ldquo;</div>
                                    </div>
                                </div>
                            </div>

                            <!-- Review 2 -->
                            <div class="bg-white rounded-xl shadow-xl p-8 flex flex-col md:flex-row items-center gap-6">
                                <img src="${pageContext.request.contextPath}/images/2150497265.jpg"
                                    alt="Guest Micheal Clordy"
                                    class="w-24 h-24 rounded-full object-cover border-4 border-white shadow-md" />
                                <div class="flex-1 text-left">
                                    <p class="text-gray-600 leading-relaxed mb-4">
                                        Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed euismod tortor
                                        vitae nisi
                                        pharetra egestas. Sed egestas sapien libero.
                                    </p>
                                    <div class="flex items-center justify-between">
                                        <div>
                                            <p class="font-bold text-primary uppercase tracking-wide">MICHEAL CLORDY</p>
                                            <p class="text-sm text-gray-500">Germany</p>
                                        </div>
                                        <div class="text-3xl text-primary">&ldquo;</div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Slider Dots -->
                        <div class="flex justify-center gap-2">
                            <span class="w-2 h-2 rounded-full bg-white/50"></span>
                            <span class="w-2 h-2 rounded-full bg-primary"></span>
                            <span class="w-2 h-2 rounded-full bg-white/50"></span>
                        </div>
                    </div>
                </section>

                <jsp:include page="includes/footer.jsp" />
            </body>

            </html>
