<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <% request.setAttribute("activePage", "contact" ); %>
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <title>Contact Us - OceanView Resort</title>
            <jsp:include page="includes/head.jsp" />
            <style>
                .hidden {
                    display: none !important;
                }
            </style>
        </head>

        <body class="bg-dark text-white min-h-screen">
            <jsp:include page="includes/header.jsp" />

            <!-- Page Header / Hero -->
            <section class="relative h-64 md:h-72 lg:h-80 flex items-center justify-center overflow-hidden">
                <div class="absolute inset-0 bg-cover bg-center"
                    style="background-image: url('${pageContext.request.contextPath}/images/2150497284.jpg')"></div>
                <div class="absolute inset-0 bg-gradient-to-b from-black/70 via-black/60 to-black/70"></div>
                <div class="relative z-10 max-w-7xl mx-auto px-6 text-center">
                    <h1 class="text-4xl md:text-5xl lg:text-6xl font-bold text-white mb-3">
                        CONTACT <span class="text-primary">US</span>
                    </h1>
                    <p class="text-sm md:text-base text-gray-300">
                        <a href="${pageContext.request.contextPath}/customer/home.jsp"
                            class="hover:text-primary transition">Home</a>
                        <span class="mx-2 text-gray-500">/</span>
                        <span class="text-primary font-semibold">Contact</span>
                    </p>
                </div>
            </section>

            <!-- Contact Section -->
            <section class="max-w-6xl mx-auto px-6 py-12">
                <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
                    <!-- Contact Form -->
                    <div class="bg-white/5 rounded-xl p-8 border border-gray-800">
                        <h2 class="text-2xl font-bold mb-6">Send us a Message</h2>
                        <form id="contactForm" onsubmit="submitForm(event)">
                            <div id="successMessage"
                                class="hidden mb-4 rounded-md bg-emerald-50 p-3 text-sm text-emerald-700"></div>
                            <div id="errorMessage" class="hidden mb-4 rounded-md bg-red-50 p-3 text-sm text-red-700">
                            </div>

                            <div class="mb-4">
                                <label class="block text-sm font-medium mb-1">Name *</label>
                                <input type="text" id="name" name="name" required
                                    class="w-full rounded-lg border border-slate-300 px-3 py-2 text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary" />
                            </div>
                            <div class="mb-4">
                                <label class="block text-sm font-medium mb-1">Email *</label>
                                <input type="email" id="email" name="email" required
                                    class="w-full rounded-lg border border-slate-300 px-3 py-2 text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary" />
                            </div>
                            <div class="mb-6">
                                <label class="block text-sm font-medium mb-1">Message *</label>
                                <textarea id="message" name="message" required rows="5"
                                    class="w-full rounded-lg border border-slate-300 px-3 py-2 text-slate-900 focus:outline-none focus:ring-2 focus:ring-primary"></textarea>
                            </div>
                            <button type="submit" id="submitBtn"
                                class="w-full px-4 py-2 bg-primary hover:bg-primary/90 rounded-lg font-semibold disabled:opacity-60 disabled:cursor-not-allowed transition">
                                Send Message
                            </button>
                        </form>
                    </div>

                    <!-- Contact Information -->
                    <div class="bg-white/5 rounded-xl p-8 border border-gray-800">
                        <h2 class="text-2xl font-bold mb-6">Get in Touch</h2>
                        <div class="space-y-6">
                            <div>
                                <div class="flex items-center gap-3 mb-2">
                                    <span class="text-2xl">ðŸ“?</span>
                                    <h3 class="font-semibold">Address</h3>
                                </div>
                                <p class="text-gray-300 ml-10">
                                    123 Ocean View Drive<br />Coastal City, CC 12345<br />United States
                                </p>
                            </div>
                            <div>
                                <div class="flex items-center gap-3 mb-2">
                                    <span class="text-2xl">ðŸ“ž</span>
                                    <h3 class="font-semibold">Phone</h3>
                                </div>
                                <p class="text-gray-300 ml-10">
                                    <a href="tel:+1234567890" class="hover:text-primary transition">+1 (234)
                                        567-8900</a>
                                </p>
                            </div>
                            <div>
                                <div class="flex items-center gap-3 mb-2">
                                    <span class="text-2xl">âœ‰ï¸?</span>
                                    <h3 class="font-semibold">Email</h3>
                                </div>
                                <p class="text-gray-300 ml-10">
                                    <a href="mailto:info@oceanviewrestaurant.com" class="hover:text-primary transition">
                                        info@oceanviewrestaurant.com
                                    </a>
                                </p>
                            </div>
                        </div>
                    </div>
                </div>
            </section>

            <script>
                const API_URL = '${pageContext.request.contextPath}';

                async function submitForm(e) {
                    e.preventDefault();

                    const name = document.getElementById('name').value;
                    const email = document.getElementById('email').value;
                    const message = document.getElementById('message').value;

                    if (!name || !email || !message) return;

                    const btn = document.getElementById('submitBtn');
                    const successEl = document.getElementById('successMessage');
                    const errorEl = document.getElementById('errorMessage');

                    btn.disabled = true;
                    btn.innerText = 'Sending...';
                    successEl.classList.add('hidden');
                    errorEl.classList.add('hidden');

                    try {
                        const res = await fetch(API_URL + '/contact', {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({ name, email, message })
                        });

                        let data = {};
                        try {
                            data = await res.json();
                        } catch (e) { } // API might not strictly return JSON yet

                        if (res.ok) {
                            successEl.innerText = data.message || 'Thank you for your message! We will get back to you soon.';
                            successEl.classList.remove('hidden');
                            document.getElementById('name').value = '';
                            document.getElementById('email').value = '';
                            document.getElementById('message').value = '';
                        } else {
                            errorEl.innerText = data.message || 'Something went wrong. Please try again later.';
                            errorEl.classList.remove('hidden');
                        }
                    } catch (err) {
                        errorEl.innerText = 'Unable to send your message at the moment. Please try again.';
                        errorEl.classList.remove('hidden');
                    } finally {
                        btn.disabled = false;
                        btn.innerText = 'Send Message';
                    }
                }
            </script>

            <jsp:include page="includes/footer.jsp" />
        </body>

        </html>
