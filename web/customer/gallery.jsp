<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <% request.setAttribute("activePage", "gallery" ); %>
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <title>Gallery - OceanView Resort</title>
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
                    style="background-image: url('${pageContext.request.contextPath}/images/3972.jpg')"></div>
                <div class="absolute inset-0 bg-gradient-to-b from-black/70 via-black/60 to-black/70"></div>
                <div class="relative z-10 max-w-7xl mx-auto px-6 text-center">
                    <h1 class="text-4xl md:text-5xl lg:text-6xl font-bold text-white mb-3">
                        PHOTO <span class="text-primary">GALLERY</span>
                    </h1>
                    <p class="text-sm md:text-base text-gray-300">
                        <a href="${pageContext.request.contextPath}/customer/home.jsp"
                            class="hover:text-primary transition">Home</a>
                        <span class="mx-2 text-gray-500">/</span>
                        <span class="text-primary font-semibold">Gallery</span>
                    </p>
                </div>
            </section>

            <!-- Category Filter -->
            <section class="max-w-7xl mx-auto px-6 py-6" id="gallery-filters">
                <div class="flex gap-4 justify-center flex-wrap">
                    <button onclick="filterGallery('all')"
                        class="gallery-btn bg-primary px-6 py-2 rounded-lg font-semibold transition"
                        data-category="all">All</button>
                    <button onclick="filterGallery('interior')"
                        class="gallery-btn bg-white/10 px-6 py-2 rounded-lg font-semibold transition"
                        data-category="interior">Interior</button>
                    <button onclick="filterGallery('food')"
                        class="gallery-btn bg-white/10 px-6 py-2 rounded-lg font-semibold transition"
                        data-category="food">Food</button>
                    <button onclick="filterGallery('events')"
                        class="gallery-btn bg-white/10 px-6 py-2 rounded-lg font-semibold transition"
                        data-category="events">Events</button>
                </div>
            </section>

            <!-- Gallery Grid -->
            <section class="max-w-7xl mx-auto px-6 py-12">
                <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6" id="gallery-grid">
                    <!-- Images will be inserted here by JS -->
                </div>
            </section>

            <!-- Lightbox -->
            <div id="lightbox" onclick="closeLightbox()"
                class="fixed inset-0 bg-black/90 z-50 flex items-center justify-center p-4 hidden">
                <div class="max-w-4xl w-full" onclick="event.stopPropagation()">
                    <button onclick="closeLightbox()"
                        class="absolute top-4 right-4 text-white text-4xl hover:text-primary transition">&times;</button>
                    <div class="bg-white/10 rounded-xl p-4">
                        <div
                            class="aspect-video bg-slate-700 rounded-lg flex items-center justify-center mb-4 overflow-hidden">
                            <img id="lightbox-img" src="" alt="" class="w-full h-full object-contain" />
                        </div>
                        <h3 id="lightbox-title" class="text-2xl font-bold text-center"></h3>
                    </div>
                </div>
            </div>

            <script>
                const ctx = "${pageContext.request.contextPath}";
                const images = [
                    { id: 1, url: ctx + '/images/2419.jpg', title: 'Infinity Pool at Sunset', category: 'interior' },
                    { id: 2, url: ctx + '/images/3970.jpg', title: 'Poolside Lounge Area', category: 'interior' },
                    { id: 3, url: ctx + '/images/3972.jpg', title: 'Tropical Garden Pool', category: 'interior' },
                    { id: 4, url: ctx + '/images/4856.jpg', title: 'Beachfront Villas', category: 'interior' },
                    { id: 5, url: ctx + '/images/2150497261.jpg', title: 'Super Deluxe Room', category: 'events' },
                    { id: 6, url: ctx + '/images/2150497265.jpg', title: 'Junior Suite Interior', category: 'events' },
                    { id: 7, url: ctx + '/images/2150497284.jpg', title: 'Executive Suite Balcony', category: 'events' }
                ];

                function renderGallery(filterCat) {
                    const grid = document.getElementById('gallery-grid');
                    grid.innerHTML = '';

                    const filtered = filterCat === 'all' ? images : images.filter(i => i.category === filterCat);

                    filtered.forEach(image => {
                        const item = document.createElement('div');
                        item.className = 'bg-white/5 rounded-xl overflow-hidden border border-gray-800 hover:bg-white/10 transition cursor-pointer group';
                        item.onclick = () => openLightbox(image);

                        item.innerHTML = `
                    <div class="aspect-square bg-slate-700 relative overflow-hidden">
                        <img src="` + image.url + `" alt="` + image.title + `" class="w-full h-full object-cover" />
                        <div class="absolute inset-0 bg-black/0 group-hover:bg-black/30 transition flex items-center justify-center">
                            <span class="opacity-0 group-hover:opacity-100 text-white font-semibold">Click to view</span>
                        </div>
                    </div>
                    <div class="p-4">
                        <h3 class="font-semibold">` + image.title + `</h3>
                        <p class="text-xs text-slate-300 capitalize">` + image.category + `</p>
                    </div>
                `;
                        grid.appendChild(item);
                    });
                }

                function filterGallery(category) {
                    document.querySelectorAll('.gallery-btn').forEach(btn => {
                        if (btn.dataset.category === category) {
                            btn.classList.replace('bg-white/10', 'bg-primary');
                        } else {
                            btn.classList.replace('bg-primary', 'bg-white/10');
                        }
                    });
                    renderGallery(category);
                }

                function openLightbox(img) {
                    const lb = document.getElementById('lightbox');
                    document.getElementById('lightbox-img').src = img.url;
                    document.getElementById('lightbox-title').innerText = img.title;
                    lb.classList.remove('hidden');
                }

                function closeLightbox() {
                    document.getElementById('lightbox').classList.add('hidden');
                }

                // Initialize
                renderGallery('all');
            </script>

            <jsp:include page="includes/footer.jsp" />
        </body>

        </html>
