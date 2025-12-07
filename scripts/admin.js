// Admin Panel JavaScript
const SUPABASE_URL = 'https://babweqxvezwltxtyqjmx.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJhYndlcXh2ZXp3bHR4dHlxam14Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjUwMTkyMTUsImV4cCI6MjA4MDU5NTIxNX0.VJyyL8he_mPFsjCJWr2GPvqCSMfyuAbaVKeUtYgK0QQ';

const supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

let allFreelancers = [];
let allBookings = [];

// Initialize admin panel
async function init() {
    try {
        await loadPlatformStats();
        await loadAllFreelancers();
        await loadAllBookings();
        setupTabs();
        renderCharts();
    } catch (error) {
        console.error('Init error:', error);
        alert('Failed to load admin panel');
    }
}

// Load platform-wide stats
async function loadPlatformStats() {
    // Get total freelancers
    const { data: freelancers, error: fError } = await supabase
        .from('freelancers')
        .select('*');

    if (!fError) {
        allFreelancers = freelancers;
        document.getElementById('totalFreelancers').textContent = freelancers.length;

        // Calculate total revenue across all freelancers
        const totalRevenue = freelancers.reduce((sum, f) => sum + parseFloat(f.total_revenue || 0), 0);
        document.getElementById('platformRevenue').textContent = `$${totalRevenue.toFixed(2)}`;
    }

    // Get total bookings
    const { data: bookings, error: bError } = await supabase
        .from('bookings')
        .select('*');

    if (!bError) {
        allBookings = bookings;
        document.getElementById('totalBookings').textContent = bookings.length;

        // Calculate platform fees (1% of total)
        const platformFees = bookings.reduce((sum, b) => sum + parseFloat(b.platform_fee_amount || 0), 0);
        const totalGMV = bookings.reduce((sum, b) => sum + parseFloat(b.total_amount || 0), 0);

        document.getElementById('totalGMV').textContent = `$${totalGMV.toFixed(2)}`;
        document.getElementById('platformFees').textContent = `$${platformFees.toFixed(2)}`;
        document.getElementById('avgBookingValue').textContent = `$${(totalGMV / bookings.length || 0).toFixed(2)}`;
    }

    // Growth calculation (placeholder)
    document.getElementById('growthRate').textContent = '+45%';
}

// Load all freelancers
async function loadAllFreelancers() {
    const { data, error } = await supabase
        .from('freelancers')
        .select('*')
        .order('created_at', { ascending: false });

    if (error) throw error;

    renderFreelancersTable(data);
}

// Render freelancers table
function renderFreelancersTable(freelancers) {
    const table = document.getElementById('freelancersTable');

    if (freelancers.length === 0) {
        table.innerHTML = '<tr><td colspan="8" class="empty-state">No freelancers yet</td></tr>';
        return;
    }

    table.innerHTML = freelancers.map(f => `
        <tr>
            <td><strong>${f.full_name}</strong></td>
            <td>${f.business_name || 'N/A'}</td>
            <td>${f.email}</td>
            <td>${f.total_bookings}</td>
            <td>$${f.total_revenue.toFixed(2)}</td>
            <td>${formatDate(f.created_at)}</td>
            <td><span class="status-badge status-${f.is_active ? 'confirmed' : 'cancelled'}">${f.is_active ? 'Active' : 'Inactive'}</span></td>
            <td><button class="btn-primary" onclick="viewFreelancer('${f.id}')">View</button></td>
        </tr>
    `).join('');
}

// Load all bookings
async function loadAllBookings() {
    const { data, error } = await supabase
        .from('bookings')
        .select(`
            *,
            freelancers (full_name, business_name),
            services (name)
        `)
        .order('created_at', { ascending: false });

    if (error) throw error;

    renderRecentBookings(data.slice(0, 10));
    renderAllBookingsTable(data);
}

// Render recent bookings
function renderRecentBookings(bookings) {
    const table = document.getElementById('recentBookingsTable');

    if (bookings.length === 0) {
        table.innerHTML = '<tr><td colspan="7" class="empty-state">No bookings yet</td></tr>';
        return;
    }

    table.innerHTML = bookings.map(b => `
        <tr>
            <td><strong>${b.freelancers?.business_name || b.freelancers?.full_name || 'N/A'}</strong></td>
            <td>${b.client_name}</td>
            <td>${b.services?.name || 'N/A'}</td>
            <td>${formatDate(b.booking_date)} ${b.time_slot}</td>
            <td>$${b.total_amount.toFixed(2)}</td>
            <td>$${b.platform_fee_amount.toFixed(2)}</td>
            <td><span class="status-badge status-${b.status}">${b.status}</span></td>
        </tr>
    `).join('');
}

// Render all bookings table
function renderAllBookingsTable(bookings) {
    const table = document.getElementById('allBookingsTable');

    if (bookings.length === 0) {
        table.innerHTML = '<tr><td colspan="8" class="empty-state">No bookings yet</td></tr>';
        return;
    }

    table.innerHTML = bookings.map(b => `
        <tr>
            <td>${b.freelancers?.business_name || 'N/A'}</td>
            <td>${b.client_name}</td>
            <td>${b.services?.name || 'N/A'}</td>
            <td>${formatDate(b.booking_date)} ${b.time_slot}</td>
            <td>$${b.total_amount.toFixed(2)}</td>
            <td>$${b.platform_fee_amount.toFixed(2)}</td>
            <td><span class="status-badge status-${b.payment_status}">${b.payment_status}</span></td>
            <td><span class="status-badge status-${b.status}">${b.status}</span></td>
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

            document.querySelectorAll('.nav-item').forEach(i => i.classList.remove('active'));
            item.classList.add('active');

            document.querySelectorAll('.tab-content').forEach(t => t.classList.remove('active'));
            document.getElementById(`${tab}-tab`).classList.add('active');
        });
    });
}

// Render charts
function renderCharts() {
    const ctx = document.getElementById('revenueChart');
    if (!ctx) return;

    new Chart(ctx, {
        type: 'line',
        data: {
            labels: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
            datasets: [{
                label: 'Platform Revenue',
                data: [0, 120, 450, 890, 1200, 1850, 2400, 3100, 3800, 4500, 5200, 6000],
                borderColor: '#667eea',
                backgroundColor: 'rgba(102, 126, 234, 0.1)',
                tension: 0.4
            }]
        },
        options: {
            responsive: true,
            plugins: {
                legend: { display: false }
            }
        }
    });
}

// View freelancer details (placeholder)
function viewFreelancer(id) {
    alert(`View freelancer: ${id}\n\nWould open detailed view with:\n- Full profile\n- Booking history\n- Revenue breakdown\n- Edit/suspend options`);
}

// Initialize
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
} else {
    init();
}

console.log('🔧 Admin panel loaded!');
