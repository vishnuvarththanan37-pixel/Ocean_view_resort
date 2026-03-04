<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<% request.setAttribute("activePage", "rooms"); %>
<!DOCTYPE html>
<html lang="en">

<head>
    <title>Rooms & Suites - OceanView Resort</title>
    <jsp:include page="includes/head.jsp" />
    <style>
        .room-card {
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        .room-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
        }
        .amenity-tag {
            display: inline-flex;
            align-items: center;
            gap: 0.25rem;
            padding: 0.25rem 0.75rem;
            background-color: #f3f4f6;
            border-radius: 9999px;
            font-size: 0.75rem;
            color: #4b5563;
        }
        .line-clamp-2 {
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
    </style>
</head>

<body class="bg-gray-50 min-h-screen text-gray-800">
    <jsp:include page="includes/header.jsp" />

    <!-- Page Header / Hero -->
    <section class="relative h-64 md:h-72 lg:h-80 flex items-center justify-center overflow-hidden">
        <div class="absolute inset-0 bg-cover bg-center"
            style="background-image: url('${pageContext.request.contextPath}/images/2150497261.jpg'); background-size: cover; background-position: center;">
        </div>
        <div class="absolute inset-0 bg-gradient-to-b from-black/70 via-black/60 to-black/70"></div>
        <div class="relative z-10 max-w-7xl mx-auto px-6 text-center">
            <h1 class="text-4xl md:text-5xl lg:text-6xl font-bold text-white mb-3">
                OUR <span class="text-primary">ROOMS</span>
            </h1>
            <p class="text-sm md:text-base text-gray-300">
                <a href="${pageContext.request.contextPath}/customer/home.jsp"
                    class="hover:text-primary transition">Home</a>
                <span class="mx-2 text-gray-500">/</span>
                <span class="text-primary font-semibold">Rooms</span>
            </p>
        </div>
    </section>

    <!-- Rooms List Section -->
    <section class="max-w-7xl mx-auto px-6 py-16">
        <div class="text-center mb-12">
            <h2 class="text-4xl font-bold mb-4">Choose Your Stay</h2>
            <p class="text-gray-500 max-w-2xl mx-auto">
                Discover our beautifully designed rooms and suites, tailored to provide the ultimate comfort and
                luxury for your stay at OceanView Resort.
            </p>
        </div>

        <!-- Filter Bar -->
        <div class="flex flex-wrap items-center justify-between gap-4 mb-8">
            <div class="flex items-center gap-2">
                <span class="text-sm font-medium text-gray-700">Sort by:</span>
                <select id="sortSelect" class="text-sm border border-gray-300 rounded-lg px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
                    <option value="price_low">Price: Low to High</option>
                    <option value="price_high">Price: High to Low</option>
                    <option value="capacity">Capacity</option>
                </select>
            </div>
            <div class="flex items-center gap-2">
                <span class="text-sm font-medium text-gray-700">Guests:</span>
                <select id="guestFilter" class="text-sm border border-gray-300 rounded-lg px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary">
                    <option value="0">Any</option>
                    <option value="2">2 Guests</option>
                    <option value="3">3 Guests</option>
                    <option value="4">4+ Guests</option>
                </select>
            </div>
        </div>

        <!-- Loading State -->
        <div id="loading" class="text-center py-16">
            <div class="inline-block animate-spin rounded-full h-12 w-12 border-4 border-primary border-t-transparent mb-4"></div>
            <p class="text-gray-500 text-lg">Loading available rooms...</p>
        </div>

        <!-- Error Message -->
        <div id="errorMsg" class="hidden text-center">
            <div class="bg-red-50 border border-red-200 rounded-lg p-6 max-w-lg mx-auto">
                <i class="fa-solid fa-exclamation-circle text-red-500 text-4xl mb-3"></i>
                <p class="text-red-600 font-medium mb-2">Oops! Something went wrong</p>
                <p class="text-red-500 text-sm mb-4" id="errorText"></p>
                <button onclick="fetchRooms()" class="px-4 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700 transition text-sm">
                    Try Again
                </button>
            </div>
        </div>

        <!-- Rooms Container -->
        <div id="rooms-container" class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8 hidden">
            <!-- Rooms will be populated dynamically -->
        </div>
    </section>

    <!-- Features Section -->
    <section class="bg-gray-100 py-12">
        <div class="max-w-7xl mx-auto px-6">
            <div class="grid grid-cols-1 md:grid-cols-3 gap-8 text-center">
                <div>
                    <i class="fa-solid fa-wifi text-3xl text-primary mb-3"></i>
                    <h4 class="font-semibold mb-2">Free Wi-Fi</h4>
                    <p class="text-sm text-gray-500">Stay connected with high-speed internet</p>
                </div>
                <div>
                    <i class="fa-solid fa-utensils text-3xl text-primary mb-3"></i>
                    <h4 class="font-semibold mb-2">Breakfast Included</h4>
                    <p class="text-sm text-gray-500">Complimentary breakfast with all rooms</p>
                </div>
                <div>
                    <i class="fa-solid fa-water text-3xl text-primary mb-3"></i>
                    <h4 class="font-semibold mb-2">Ocean View</h4>
                    <p class="text-sm text-gray-500">Spectacular views from every room</p>
                </div>
            </div>
        </div>
    </section>

    <jsp:include page="includes/footer.jsp" />

    <script>
        const API_URL = '${pageContext.request.contextPath}';
        let allRooms = []; // Store all rooms for filtering/sorting

        // Sample room data for fallback
        const sampleRooms = [
            {
                id: 1,
                typeName: 'Standard Room',
                description: 'Comfortable room with modern amenities, perfect for solo travelers or couples.',
                ratePerNight: 15000,
                maxOccupancy: 2,
                imageUrl: '${pageContext.request.contextPath}/images/rooms/standard.jpg',
                amenities: ['WiFi', 'TV', 'AC']
            },
            {
                id: 2,
                typeName: 'Deluxe Ocean View',
                description: 'Spacious room with breathtaking ocean views, king-size bed, and luxury bathroom.',
                ratePerNight: 25000,
                maxOccupancy: 2,
                imageUrl: '${pageContext.request.contextPath}/images/rooms/deluxe.jpg',
                amenities: ['WiFi', 'TV', 'AC', 'Mini Bar', 'Ocean View']
            },
            {
                id: 3,
                typeName: 'Executive Suite',
                description: 'Our finest suite with separate living area, premium amenities, and panoramic views.',
                ratePerNight: 45000,
                maxOccupancy: 4,
                imageUrl: '${pageContext.request.contextPath}/images/rooms/suite.jpg',
                amenities: ['WiFi', 'TV', 'AC', 'Mini Bar', 'Living Room', 'Jacuzzi']
            },
            {
                id: 4,
                typeName: 'Family Room',
                description: 'Perfect for families, featuring two queen beds and extra space for children.',
                ratePerNight: 35000,
                maxOccupancy: 4,
                imageUrl: '${pageContext.request.contextPath}/images/rooms/family.jpg',
                amenities: ['WiFi', 'TV', 'AC', 'Mini Bar', 'Kids Corner']
            },
            {
                id: 5,
                typeName: 'Presidential Suite',
                description: 'Ultimate luxury with panoramic ocean views, private terrace, and butler service.',
                ratePerNight: 75000,
                maxOccupancy: 2,
                imageUrl: '${pageContext.request.contextPath}/images/rooms/presidential.jpg',
                amenities: ['WiFi', 'TV', 'AC', 'Mini Bar', 'Private Terrace', 'Butler Service']
            }
        ];

        async function fetchRooms() {
            // Show loading, hide others
            document.getElementById('loading').classList.remove('hidden');
            document.getElementById('errorMsg').classList.add('hidden');
            document.getElementById('rooms-container').classList.add('hidden');

            try {
                // Try multiple possible endpoints
                const endpoints = [
                    API_URL + '/api/rooms/types',
                    API_URL + '/api/room-types',
                    API_URL + '/api/rooms',
                    API_URL + '/rooms/types',
                    API_URL + '/room-types'
                ];

                let data = null;
                let response = null;

                // Try each endpoint until one works
                for (const endpoint of endpoints) {
                    try {
                        console.log('Trying endpoint:', endpoint);
                        response = await fetch(endpoint, {
                            method: 'GET',
                            headers: {
                                'Content-Type': 'application/json',
                                'Cache-Control': 'no-cache'
                            }
                        });
                        
                        if (response.ok) {
                            data = await response.json();
                            console.log('Success with endpoint:', endpoint, data);
                            break;
                        }
                    } catch (e) {
                        console.log('Endpoint failed:', endpoint, e.message);
                        continue;
                    }
                }

                // If all endpoints failed, use sample data
                if (!data) {
                    console.log('All endpoints failed, using sample data');
                    renderRooms(sampleRooms);
                    return;
                }

                // Parse the response data (handle different response structures)
                let rooms = [];
                
                if (Array.isArray(data)) {
                    rooms = data;
                } else if (data.success && Array.isArray(data.roomTypes)) {
                    rooms = data.roomTypes;
                } else if (data.success && Array.isArray(data.data)) {
                    rooms = data.data;
                } else if (data.roomTypes && Array.isArray(data.roomTypes)) {
                    rooms = data.roomTypes;
                } else if (data.rooms && Array.isArray(data.rooms)) {
                    rooms = data.rooms;
                } else if (data.data && Array.isArray(data.data)) {
                    rooms = data.data;
                } else {
                    // If we got data but can't parse it, use sample
                    console.warn('Unexpected data structure:', data);
                    rooms = sampleRooms;
                }

                // Ensure rooms is an array and has items
                if (!rooms || rooms.length === 0) {
                    console.warn('No rooms found in response, using sample data');
                    rooms = sampleRooms;
                }

                // Store and render rooms
                allRooms = rooms.map(room => ({
                    id: room.id || room.roomTypeId || Math.random(),
                    typeName: room.typeName || room.name || room.roomType || 'Standard Room',
                    description: room.description || 'Experience luxury and comfort in our beautifully appointed room.',
                    ratePerNight: Number(room.ratePerNight || room.price || room.basePrice || 0),
                    maxOccupancy: Number(room.maxOccupancy || room.capacity || 2),
                    imageUrl: room.imageUrl || room.image || getDefaultImage(room.typeName),
                    amenities: room.amenities || ['WiFi', 'TV', 'AC']
                }));

                renderRooms(allRooms);

            } catch (error) {
                console.error('Error fetching rooms:', error);
                
                // Show error message
                document.getElementById('errorText').innerText = error.message || 'Unable to load rooms. Please try again.';
                document.getElementById('errorMsg').classList.remove('hidden');
                
                // Fallback to sample data
                console.log('Falling back to sample data');
                allRooms = sampleRooms;
                renderRooms(sampleRooms);
                
            } finally {
                document.getElementById('loading').classList.add('hidden');
            }
        }

        // Helper function to get default image based on room type
        function getDefaultImage(roomType) {
            const type = (roomType || '').toLowerCase();
            if (type.includes('suite')) {
                return '${pageContext.request.contextPath}/images/2150497284.jpg';
            } else if (type.includes('deluxe')) {
                return '${pageContext.request.contextPath}/images/2150497265.jpg';
            } else {
                return '${pageContext.request.contextPath}/images/2150497261.jpg';
            }
        }

        function renderRooms(rooms) {
            const container = document.getElementById('rooms-container');
            container.classList.remove('hidden');

            if (!rooms || rooms.length === 0) {
                container.innerHTML = `
                    <div class="col-span-full text-center py-12">
                        <i class="fa-solid fa-door-open text-5xl text-gray-300 mb-3"></i>
                        <p class="text-gray-500">No rooms available at the moment.</p>
                    </div>
                `;
                return;
            }

            let html = '';
            rooms.forEach((room) => {
                // Format price with thousand separators
                const price = room.ratePerNight.toLocaleString('en-LK', {
                    minimumFractionDigits: 0,
                    maximumFractionDigits: 0
                });

                // Create amenities HTML - FIXED: Removed JSP EL and used pure JavaScript
                let amenitiesHtml = '';
                if (room.amenities && room.amenities.length > 0) {
                    // Show first 3 amenities
                    for (let i = 0; i < Math.min(3, room.amenities.length); i++) {
                        amenitiesHtml += `<span class="amenity-tag"><i class="fa-solid fa-check text-primary"></i> ${room.amenities[i]}</span>`;
                    }
                    
                    // Show count of remaining amenities if more than 3
                    if (room.amenities.length > 3) {
                        amenitiesHtml += `<span class="text-xs text-gray-400">+${room.amenities.length - 3} more</span>`;
                    }
                }

                html += `
                    <div class="room-card bg-white rounded-xl shadow-lg overflow-hidden flex flex-col">
                        <div class="aspect-[16/9] overflow-hidden relative group">
                            <img src="${room.imageUrl}" 
                                 alt="${room.typeName}" 
                                 class="w-full h-full object-cover group-hover:scale-110 transition-transform duration-500"
                                 onerror="this.src='${API_URL}/images/2150497261.jpg'">
                            <div class="absolute top-4 right-4 bg-white px-3 py-1 rounded-full shadow-lg">
                                <span class="text-primary font-bold">LKR ${price}</span>
                                <span class="text-xs text-gray-500">/night</span>
                            </div>
                        </div>
                        
                        <div class="p-6 flex flex-col flex-grow">
                            <div class="flex justify-between items-start mb-3">
                                <h3 class="text-xl font-bold text-gray-800">${room.typeName}</h3>
                                <div class="flex items-center gap-1 text-sm text-gray-600">
                                    <i class="fa-solid fa-user text-primary"></i>
                                    <span>${room.maxOccupancy}</span>
                                </div>
                            </div>
                            
                            <p class="text-gray-500 text-sm mb-4 line-clamp-2">${room.description}</p>
                            
                            <div class="flex flex-wrap gap-2 mb-4">
                                ${amenitiesHtml}
                            </div>
                            
                            <div class="mt-auto">
                                <a href="${API_URL}/customer/reservations/add.jsp?roomTypeId=${room.id}" 
                                   class="block text-center w-full px-4 py-3 bg-primary hover:bg-primary/90 text-white font-semibold rounded-lg transition transform hover:scale-[1.02]">
                                    <i class="fa-regular fa-calendar-check mr-2"></i>
                                    BOOK NOW
                                </a>
                            </div>
                        </div>
                    </div>
                `;
            });

            container.innerHTML = html;
        }

        // Filter and sort functionality
        function filterAndSortRooms() {
            if (!allRooms.length) return;

            const guestFilter = document.getElementById('guestFilter').value;
            const sortBy = document.getElementById('sortSelect').value;

            let filteredRooms = [...allRooms];

            // Apply guest filter
            if (guestFilter !== '0') {
                const minGuests = parseInt(guestFilter);
                filteredRooms = filteredRooms.filter(room => room.maxOccupancy >= minGuests);
            }

            // Apply sorting
            filteredRooms.sort((a, b) => {
                switch(sortBy) {
                    case 'price_low':
                        return a.ratePerNight - b.ratePerNight;
                    case 'price_high':
                        return b.ratePerNight - a.ratePerNight;
                    case 'capacity':
                        return a.maxOccupancy - b.maxOccupancy;
                    default:
                        return 0;
                }
            });

            renderRooms(filteredRooms);
        }

        // Add event listeners for filters
        document.addEventListener('DOMContentLoaded', function() {
            fetchRooms();
            
            document.getElementById('sortSelect').addEventListener('change', filterAndSortRooms);
            document.getElementById('guestFilter').addEventListener('change', filterAndSortRooms);
        });
    </script>
</body>

</html>