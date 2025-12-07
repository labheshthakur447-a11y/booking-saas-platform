// Dashboard JavaScript - Simplified version
const SUPABASE_URL = 'https://babweqxvezwltxtyqjmx.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJhYndlcXh2ZXp3bHR4dHlxam14Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjUwMTkyMTUsImV4cCI6MjA4MDU5NTIxNX0.VJyyL8he_mPFsjCJWr2GPvqCSMfyuAbaVKeUtYgK0QQ';

const supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

let currentFreelancer = null;
let allBookings = [];

// Initialize dashboard
async function init() {
    try {
        // For demo: Use test freelancer (in production, get from auth session)
        await loadFreelancer('jane@example.com');
        await loadBookings();
        setupTabs();
        setupCopyLink();
    } catch (error) {
        console.error('Init error:', error);
        alert('Failed to load dashboard. Please refresh.');
    }
}

// Load freelancer data
async function loadFreelancer(email) {
    const { data, error } = await supabase
        .from('freelancers')
        .select('*')
        .eq('email', email)
        .single();

    if (error) throw error;

    currentFreelancer = data;

    // Update UI
    document.getElementById('userName').textContent = data.full_name;
    document.getElementById('totalBookings').textContent = data.total_bookings;
    document.getElementById('totalRevenue').textContent = `$${data.total_revenue.toFixed(2)}`;

    // Booking link
    const bookingLink = `https://yourbookingapp.com/book?slug=${data.booking_slug}`;
    document.getElementById('bookingLinkInput').value = bookingLink;

    // Settings form
    if (document.getElementById('settingsName')) {
        document.getElementById('settingsName').value = data.full_name || '';
        document.getElementById('settingsBusinessName').value = data.business_name || '';
        document.getElementById('settingsBio').value = data.bio || '';
        document.getElementById('settingsSlug').value = data.booking_slug || '';
    }
}

// Load bookings
async function loadBookings() {
    const { data, error } = await supabase
        .from('bookings')
        .select(`
            *,
            services (name)
        `)
        .eq('freelancer_id', currentFreelancer.id)
        .order('booking_date', { ascending: false });

    if (error) throw error;

    allBookings = data;

    // Calculate stats
    const upcoming = data.filter(b => b.status === 'confirmed' && new Date(b.booking_date) > new Date()).length;
    const completed = data.filter(b => b.status === 'completed').length;

    document.getElementById('upcomingBookings').textContent = upcoming;
    document.getElementById('completedBookings').textContent = completed;

    // Render tables
    renderRecentBookings(data.slice(0, 5));
    renderAllBookings(data);
}

// Render recent bookings
function renderRecentBookings(bookings) {
    const table = document.getElementById('recentBookingsTable');

    if (bookings.length === 0) {
        table.innerHTML = '<tr><td colspan="6" class="empty-state">No bookings yet</td></tr>';
        return;
    }

    table.innerHTML = bookings.map(b => `
        <tr>
            <td><strong>${b.client_name}</strong></td>
            <td>${b.services?.name || 'N/A'}</td>
            <td>${formatDate(b.booking_date)} at ${b.time_slot}</td>
            <td>$${b.total_amount.toFixed(2)}</td>
            <td><span class="status-badge status-${b.status}">${b.status}</span></td>
            <td><button class="btn-primary" onclick="viewBooking('${b.id}')">View</button></td>
        </tr>
    `).join('');
}

// Render all bookings
function renderAllBookings(bookings) {
    const table = document.getElementById('allBookingsTable');

    if (bookings.length === 0) {
        table.innerHTML = '<tr><td colspan="8" class="empty-state">No bookings yet</td></tr>';
        return;
    }

    table.innerHTML = bookings.map(b => `
        <tr>
            <td><strong>${b.client_name}</strong></td>
            <td>${b.client_email}</td>
            <td>${b.services?.name || 'N/A'}</td>
            <td>${formatDate(b.booking_date)} at ${b.time_slot}</td>
            <td>$${b.total_amount.toFixed(2)}</td>
            <td><span class="status-badge status-${b.payment_status}">${b.payment_status}</span></td>
            <td><span class="status-badge status-${b.status}">${b.status}</span></td>
            <td><button class="btn-primary" onclick="viewBooking('${b.id}')">View</button></td>
        </tr>
    `).join('');
}

// Format date
function formatDate(dateStr) {
    const date = new Date(dateStr);
    return date.toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
}

// Setup tabs
function setupTabs() {
    document.querySelectorAll('.nav-item').forEach(item => {
        item.addEventListener('click', (e) => {
            e.preventDefault();
            const tab = item.dataset.tab;

            // Update active states
            document.querySelectorAll('.nav-item').forEach(i => i.classList.remove('active'));
            item.classList.add('active');

            document.querySelectorAll('.tab-content').forEach(t => t.classList.remove('active'));
            document.getElementById(`${tab}-tab`).classList.add('active');
        });
    });
}

// Setup copy link
function setupCopyLink() {
    document.getElementById('copyLinkBtn').addEventListener('click', () => {
        const input = document.getElementById('bookingLinkInput');
        input.select();
        document.execCommand('copy');

        const btn = document.getElementById('copyLinkBtn');
        btn.textContent = '✓ Copied!';
        setTimeout(() => {
            btn.textContent = '📋 Copy';
        }, 2000);
    });
}

// View booking (placeholder)
function viewBooking(id) {
    alert(`Viewing booking ${id}\n\nThis would open a detailed view of the booking.`);
}

// Initialize on load
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
} else {
    init();
}

console.log('📊 Dashboard loaded!');
