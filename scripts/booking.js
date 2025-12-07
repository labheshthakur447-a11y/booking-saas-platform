// 🚀 SIMPLE Payment Flow - UPI for India, PayPal for International
// NO payment gateway needed! Launch TODAY with $0 setup!

const SUPABASE_URL = 'https://babweqxvezwltxtyqjmx.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJhYndlcXh2ZXp3bHR4dHlxam14Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjUwMTkyMTUsImV4cCI6MjA4MDU5NTIxNX0.VJyyL8he_mPFsjCJWr2GPvqCSMfyuAbaVKeUtYgK0QQ';

const supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

let currentFreelancer = null;
let currentServices = [];
let selectedService = null;

// DOM Elements
const servicesContainer = document.getElementById('servicesContainer');
const bookingFormContainer = document.getElementById('bookingFormContainer');
const bookingForm = document.getElementById('bookingForm');
const totalAmountEl = document.getElementById('totalAmount');
const depositAmountEl = document.getElementById('depositAmount');
const payButton = document.getElementById('payButton');
const successModal = document.getElementById('successModal');
const loadingOverlay = document.getElementById('loadingOverlay');

// Initialize
async function init() {
    const urlParams = new URLSearchParams(window.location.search);
    const slug = urlParams.get('slug') || 'demo-freelancer';

    try {
        await loadFreelancer(slug);
        await loadServices();
        setupForm();
    } catch (error) {
        console.error('Init error:', error);
        alert('Failed to load booking page. Please check the URL and try again.');
    }
}

// Load freelancer
async function loadFreelancer(slug) {
    const { data, error } = await supabase
        .from('freelancers')
        .select('*')
        .eq('booking_slug', slug)
        .eq('is_active', true)
        .single();

    if (error) throw new Error('Freelancer not found');

    currentFreelancer = data;
    document.title = `📅 Book with ${data.full_name}`;
    document.getElementById('freelancerName').textContent = data.business_name || data.full_name;
    document.getElementById('freelancerBio').textContent = data.bio || 'Book your appointment';

    const initials = data.full_name.split(' ').map(n => n[0]).join('').toUpperCase().slice(0, 2);
    document.getElementById('avatarInitials').textContent = initials;
    document.getElementById('freelancerId').value = data.id;
}

// Load services
async function loadServices() {
    const { data, error } = await supabase
        .from('services')
        .select('*')
        .eq('freelancer_id', currentFreelancer.id)
        .eq('is_active', true)
        .order('display_order');

    if (error) throw error;
    currentServices = data;
    renderServices();
}

// Render services
function renderServices() {
    if (currentServices.length === 0) {
        servicesContainer.innerHTML = '<p style="grid-column: 1/-1; text-align: center; color: #86868B;">No services available.</p>';
        return;
    }

    servicesContainer.innerHTML = currentServices.map(service => `
        <div class="service-card" data-service-id="${service.id}">
            <div class="service-name">${service.name}</div>
            <div class="service-description">${service.description || 'Professional service'}</div>
            <div class="service-details">
                <div>
                    <div class="service-duration">⏱️ ${service.duration_minutes} min</div>
                </div>
                <div style="text-align: right;">
                    <div class="service-price">${service.currency === 'INR' ? '₹' : '$'}${service.price.toFixed(2)}</div>
                    <div class="service-deposit">${service.currency === 'INR' ? '₹' : '$'}${service.deposit_amount.toFixed(2)} deposit</div>
                </div>
            </div>
        </div>
    `).join('');

    document.querySelectorAll('.service-card').forEach(card => {
        card.addEventListener('click', () => selectService(card.dataset.serviceId));
    });
}

// Select service
function selectService(serviceId) {
    selectedService = currentServices.find(s => s.id === serviceId);

    document.querySelectorAll('.service-card').forEach(card => {
        card.classList.toggle('selected', card.dataset.serviceId === serviceId);
    });

    bookingFormContainer.style.display = 'block';
    document.getElementById('selectedServiceId').value = serviceId;

    const currencySymbol = selectedService.currency === 'INR' ? '₹' : '$';
    totalAmountEl.textContent = `${currencySymbol}${selectedService.price.toFixed(2)}`;
    depositAmountEl.textContent = `${currencySymbol}${selectedService.deposit_amount.toFixed(2)}`;

    // Show payment instructions
    showPaymentInstructions();

    setTimeout(() => {
        bookingFormContainer.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }, 100);
}

// Show payment instructions based on currency/location
function showPaymentInstructions() {
    const paymentInfo = document.getElementById('paymentInfo') || createPaymentInfoSection();
    const currencySymbol = selectedService.currency === 'INR' ? '₹' : '$';

    if (selectedService.currency === 'INR') {
        // Indian payment - UPI/Google Pay
        const upiId = currentFreelancer.upi_id || currentFreelancer.phone || '9876543210@paytm';
        paymentInfo.innerHTML = `
            <h3>💳 Payment Details</h3>
            <div style="background: rgba(0, 130, 251, 0.05); padding: 20px; border-radius: 12px; margin: 16px 0;">
                <p style="margin-bottom: 12px; font-size: 15px; color: #86868B;">Pay deposit amount to:</p>
                <div style="display: flex; justify-content: space-between; align-items: center; background: white; padding: 16px; border-radius: 8px; border: 1px solid #e5e7eb;">
                    <div>
                        <div style="font-size: 13px; color: #86868B; margin-bottom: 4px;">Google Pay / PhonePe / Paytm</div>
                        <div style="font-size: 20px; font-weight: 700; color: #0082FB; font-family: monospace;">${upiId}</div>
                    </div>
                    <button onclick="copyUPI('${upiId}')" style="padding: 8px 16px; background: #0082FB; color: white; border: none; border-radius: 8px; cursor: pointer; font-weight: 600;">
                        📋 Copy
                    </button>
                </div>
                <p style="margin-top: 12px; font-size: 14px; color: #86868B;">Amount: <strong style="color: #0082FB;">${currencySymbol}${selectedService.deposit_amount.toFixed(2)}</strong></p>
            </div>
        `;
    } else {
        // International payment - PayPal
        const paypalEmail = currentFreelancer.paypal_email || currentFreelancer.email;
        paymentInfo.innerHTML = `
            <h3>💳 Payment Details</h3>
            <div style="background: rgba(0, 130, 251, 0.05); padding: 20px; border-radius: 12px; margin: 16px 0;">
                <p style="margin-bottom: 12px; font-size: 15px; color: #86868B;">Send payment via PayPal to:</p>
                <div style="display: flex; justify-content: space-between; align-items: center; background: white; padding: 16px; border-radius: 8px; border: 1px solid #e5e7eb;">
                    <div>
                        <div style="font-size: 13px; color: #86868B; margin-bottom: 4px;">PayPal</div>
                        <div style="font-size: 18px; font-weight: 700; color: #0082FB;">${paypalEmail}</div>
                    </div>
                    <button onclick="copyPayPal('${paypalEmail}')" style="padding: 8px 16px; background: #0082FB; color: white; border: none; border-radius: 8px; cursor: pointer; font-weight: 600;">
                        📋 Copy
                    </button>
                </div>
                <p style="margin-top: 12px; font-size: 14px; color: #86868B;">Amount: <strong style="color: #0082FB;">${currencySymbol}${selectedService.deposit_amount.toFixed(2)}</strong></p>
            </div>
        `;
    }

    // Update button text
    payButton.textContent = '✅ I\'ve Sent Payment';
}

// Create payment info section
function createPaymentInfoSection() {
    const section = document.createElement('div');
    section.id = 'paymentInfo';
    section.style.marginTop = '24px';

    const paymentSummary = document.querySelector('.payment-summary');
    paymentSummary.parentNode.insertBefore(section, paymentSummary.nextSibling);

    return section;
}

// Copy functions
window.copyUPI = function (upiId) {
    navigator.clipboard.writeText(upiId);
    alert('✅ UPI ID copied! Open Google Pay/PhonePe and paste to pay.');
};

window.copyPayPal = function (email) {
    navigator.clipboard.writeText(email);
    alert('✅ PayPal email copied! Go to PayPal and send payment.');
};

// Setup form
function setupForm() {
    const today = new Date().toISOString().split('T')[0];
    document.getElementById('bookingDate').setAttribute('min', today);
    bookingForm.addEventListener('submit', handleBooking);
}

// Handle booking - NO payment gateway, just confirmation
async function handleBooking(e) {
    e.preventDefault();

    if (!selectedService) {
        alert('Please select a service first');
        return;
    }

    payButton.disabled = true;
    payButton.innerHTML = '<span class="spinner"></span> Creating booking...';
    loadingOverlay.classList.add('show');

    try {
        // Create booking with PENDING payment status
        const bookingData = {
            freelancer_id: currentFreelancer.id,
            service_id: selectedService.id,
            booking_date: document.getElementById('bookingDate').value,
            time_slot: document.getElementById('timeSlot').value,
            client_name: document.getElementById('clientName').value,
            client_email: document.getElementById('clientEmail').value,
            client_phone: document.getElementById('clientPhone').value || null,
            client_notes: document.getElementById('clientNotes').value || null,
            total_amount: selectedService.price,
            deposit_amount: selectedService.deposit_amount,
            currency: selectedService.currency,
            payment_status: 'pending', // Freelancer will confirm
            status: 'pending_payment',
            booking_source: 'direct',
            platform_fee_percentage: 0.00,
            platform_fee_amount: 0.00,
        };

        const { data: booking, error } = await supabase
            .from('bookings')
            .insert([bookingData])
            .select()
            .single();

        if (error) throw error;

        console.log('✅ Booking created:', booking);

        // Show success
        loadingOverlay.classList.remove('show');
        showSuccess();
        createConfetti();

    } catch (error) {
        console.error('Booking error:', error);
        loadingOverlay.classList.remove('show');
        alert(`Error: ${error.message}\n\nPlease try again.`);

        payButton.disabled = false;
        payButton.textContent = '✅ I\'ve Sent Payment';
    }
}

// Show success
function showSuccess() {
    const currencySymbol = selectedService.currency === 'INR' ? '₹' : '$';
    document.getElementById('successMessage').innerHTML = `
        <h2 style="margin-bottom: 16px;">🎉 Booking Request Sent!</h2>
        <p style="margin-bottom: 12px;">Your booking with <strong>${currentFreelancer.business_name || currentFreelancer.full_name}</strong> is pending payment confirmation.</p>
        <p style="margin-bottom: 12px;"><strong>Deposit Amount:</strong> ${currencySymbol}${selectedService.deposit_amount.toFixed(2)}</p>
        <p style="color: #86868B; font-size: 14px;">The freelancer will confirm your booking once they receive the payment. You'll receive an email confirmation shortly!</p>
    `;
    successModal.classList.add('show');
}

// Confetti
function createConfetti() {
    const colors = ['#0082FB', '#34C759', '#FF3B30', '#FF9500'];
    for (let i = 0; i < 50; i++) {
        setTimeout(() => {
            const confetti = document.createElement('div');
            confetti.style.position = 'fixed';
            confetti.style.width = '10px';
            confetti.style.height = '10px';
            confetti.style.backgroundColor = colors[Math.floor(Math.random() * colors.length)];
            confetti.style.left = Math.random() * 100 + '%';
            confetti.style.top = '-10px';
            confetti.style.zIndex = '9999';
            confetti.style.animation = 'confettiFall 3s linear forwards';
            document.body.appendChild(confetti);
            setTimeout(() => confetti.remove(), 3000);
        }, i * 30);
    }
}

// Confetti animation
const style = document.createElement('style');
style.textContent = `
    @keyframes confettiFall {
        to {
            transform: translateY(100vh) rotate(360deg);
            opacity: 0;
        }
    }
`;
document.head.appendChild(style);

// Initialize
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
} else {
    init();
}

console.log('💰 Simple payment booking loaded - Launch TODAY with $0!');
