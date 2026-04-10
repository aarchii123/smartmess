</div><!-- end main-content -->
</div><!-- end page-wrapper -->

<footer class="smart-footer">
    <p>&copy; 2026 MSU Smart Mess Portal &mdash; Maharaja Sayajirao University of Baroda. All rights reserved.
    &nbsp;|&nbsp; <a href="${pageContext.request.contextPath}/all-menus" style="color:#60a5fa;text-decoration:none;">View All Mess Menus (Open)</a>
    </p>
</footer>

<!-- ====== CHATBOT WIDGET ====== -->
<div id="chatbot-container" style="position:fixed;bottom:28px;right:28px;z-index:9999;font-family:'Inter',sans-serif;">
    <!-- Chat Button -->
    <button id="chatbot-btn" onclick="toggleChat()" title="Help / Chat"
        style="width:58px;height:58px;border-radius:50%;background:linear-gradient(135deg,#1a56db,#7c3aed);color:#fff;border:none;cursor:pointer;box-shadow:0 6px 24px rgba(26,86,219,0.4);font-size:1.4rem;display:flex;align-items:center;justify-content:center;transition:all 0.3s;animation:chatPulse 2.5s infinite;">
        <i class="fas fa-robot" id="chat-icon"></i>
    </button>
    <!-- Chat Badge notification -->
    <span id="chat-badge" style="position:absolute;top:-4px;right:-4px;background:#ef4444;color:#fff;border-radius:50%;width:20px;height:20px;font-size:0.65rem;display:flex;align-items:center;justify-content:center;font-weight:700;animation:bounce 1s infinite alternate;">1</span>

    <!-- Chat Popup -->
    <div id="chatbot-popup" style="display:none;position:absolute;bottom:70px;right:0;width:340px;background:#fff;border-radius:20px;box-shadow:0 20px 60px rgba(0,0,0,0.2);overflow:hidden;animation:slideUp 0.3s ease;">
        <!-- Header -->
        <div style="background:linear-gradient(135deg,#1a56db,#7c3aed);color:#fff;padding:16px 20px;display:flex;justify-content:space-between;align-items:center;">
            <div style="display:flex;align-items:center;gap:10px;">
                <div style="width:36px;height:36px;border-radius:50%;background:rgba(255,255,255,0.25);display:flex;align-items:center;justify-content:center;font-size:1.1rem;"><i class="fas fa-robot"></i></div>
                <div>
                    <div style="font-weight:700;font-size:0.95rem;">SmartMess Assistant</div>
                    <div style="font-size:0.75rem;opacity:0.85;"><span style="display:inline-block;width:7px;height:7px;border-radius:50%;background:#4ade80;margin-right:4px;vertical-align:middle;"></span>Online</div>
                </div>
            </div>
            <button onclick="toggleChat()" style="background:rgba(255,255,255,0.2);border:none;color:#fff;border-radius:50%;width:28px;height:28px;cursor:pointer;font-size:0.9rem;display:flex;align-items:center;justify-content:center;"><i class="fas fa-times"></i></button>
        </div>

        <!-- Messages -->
        <div id="chat-messages" style="height:300px;overflow-y:auto;padding:16px;display:flex;flex-direction:column;gap:10px;background:#f8fafc;">
            <div class="chat-msg bot">
                <div style="background:#fff;border-radius:14px 14px 14px 4px;padding:12px 14px;max-width:88%;box-shadow:0 2px 8px rgba(0,0,0,0.08);font-size:0.875rem;color:#1e293b;line-height:1.5;">
                    Hi! I'm your <strong>SmartMess Assistant</strong>. How can I help you today?
                </div>
            </div>
            <div class="chat-msg bot">
                <div style="background:#fff;border-radius:14px;padding:10px 14px;max-width:95%;box-shadow:0 2px 8px rgba(0,0,0,0.08);font-size:0.8rem;color:#374151;">
                    Quick topics:<br>
                    <button onclick="askQuestion('How do I book a meal?')" style="margin:3px;padding:5px 10px;border-radius:20px;border:1px solid #e2e8f0;background:#eff6ff;color:#1a56db;cursor:pointer;font-size:0.75rem;">Book a Meal</button>
                    <button onclick="askQuestion('How do I track my order?')" style="margin:3px;padding:5px 10px;border-radius:20px;border:1px solid #e2e8f0;background:#eff6ff;color:#1a56db;cursor:pointer;font-size:0.75rem;">Track Order</button>
                    <button onclick="askQuestion('How can caterers add menus?')" style="margin:3px;padding:5px 10px;border-radius:20px;border:1px solid #e2e8f0;background:#eff6ff;color:#1a56db;cursor:pointer;font-size:0.75rem;">Add Menu</button>
                    <button onclick="askQuestion('How do I generate an invoice?')" style="margin:3px;padding:5px 10px;border-radius:20px;border:1px solid #e2e8f0;background:#eff6ff;color:#1a56db;cursor:pointer;font-size:0.75rem;">Invoices</button>
                    <button onclick="askQuestion('What are the meal timings?')" style="margin:3px;padding:5px 10px;border-radius:20px;border:1px solid #e2e8f0;background:#eff6ff;color:#1a56db;cursor:pointer;font-size:0.75rem;">Meal Timings</button>
                </div>
            </div>
        </div>

        <!-- Input -->
        <div style="padding:12px 16px;border-top:1px solid #e2e8f0;display:flex;gap:8px;background:#fff;">
            <input type="text" id="chat-input" placeholder="Ask me anything..." onkeypress="if(event.key==='Enter')sendChat()"
                style="flex:1;border:1.5px solid #e2e8f0;border-radius:20px;padding:9px 16px;font-size:0.875rem;outline:none;font-family:inherit;"
                onfocus="this.style.borderColor='#1a56db'" onblur="this.style.borderColor='#e2e8f0'">
            <button onclick="sendChat()"
                style="background:linear-gradient(135deg,#1a56db,#7c3aed);color:#fff;border:none;border-radius:50%;width:38px;height:38px;cursor:pointer;font-size:1rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;">
                <i class="fas fa-paper-plane"></i>
            </button>
        </div>
    </div>
</div>

<style>
@keyframes chatPulse { 0%,100%{box-shadow:0 6px 24px rgba(26,86,219,0.4);} 50%{box-shadow:0 6px 32px rgba(26,86,219,0.7),0 0 0 8px rgba(26,86,219,0.1);} }
@keyframes bounce { from{transform:scale(1);} to{transform:scale(1.2);} }
@keyframes slideUp { from{opacity:0;transform:translateY(20px);} to{opacity:1;transform:translateY(0);} }
</style>

<script>
var chatOpen = false;
var knowledgeBase = {
    "book a meal": "<b>How to Book a Meal:</b><br>1. Log in as a <b>Student</b> using your PRN number<br>2. Go to <b>View Menu</b> to browse today's menus<br>3. Click <b>'Book This Meal'</b> for the full meal or <b>'Book This Item'</b> for a single dish<br>4. Choose hall, date, meal type and confirm<br>5. You can track your booking in <b>Track Orders</b>",
    "track": "<b>Track Your Order:</b><br>1. Go to <b>Track Orders</b> tab after logging in<br>2. You'll see all your bookings with live status<br>3. Progress steps: Pending > Confirmed > Preparing > Ready > Delivered<br>4. Faculty can also see the live map location",
    "invoice": "<b>Invoices (Faculty Guest Bookings Only):</b><br>1. Log in as <b>Faculty</b><br>2. Go to <b>Dashboard > Book Guest Refreshment</b><br>3. Fill in: hall, meal type, date, guest count, occasion<br>4. Invoice is auto-generated after guest booking<br>5. View/print invoices under <b>Invoices tab</b><br><br>Note: Personal meal bookings do NOT generate invoices.",
    "caterer": "<b>Adding Menus (Caterer):</b><br>1. Log in as <b>Caterer</b><br>2. Go to <b>Manage Menu</b><br>3. Select date, meal type, add items with prices<br>4. Click <b>Save Menu</b><br>5. Your menu is instantly visible to students and faculty",
    "menu": "<b>Viewing Menus:</b><br>- <b>Public:</b> Visit <a href='/all-menus' style='color:#1a56db;'>All Mess Menus</a> - no login needed!<br>- <b>Students:</b> View Menu tab - filter by date and hall<br>- <b>Faculty:</b> View Menu tab<br>All halls: Hansa Mehta, Kasturba Gandhi, Pandita Gargi, Sarojini Devi, Central Canteen",
    "demo": "<b>Login Information:</b><br>Please use your <b>registered PRN</b> (for Students) or <b>official email</b> (for Faculty/Caterer) to log in. If you haven't registered yet, please use the registration link on the login page.",
    "delivery": "<b>Delivery and Location Tracking:</b><br>- <b>Caterers</b> can update delivery status and live location from their dashboard<br>- <b>Faculty</b> can see the live map of their guest refreshment deliveries<br>- Students see status steps (no map) for privacy",
    "register": "<b>Student Registration:</b><br>1. Click <b>Register here</b> on the Student Login page<br>2. Enter your 10-digit PRN number<br>3. Fill in your details and set a password<br>4. Login with your PRN",
    "hall": "<b>Available Mess Halls:</b><br>- Hansa Mehta Hall<br>- Kasturba Gandhi Hall<br>- Pandita Gargi Hall<br>- Sarojini Devi Hall<br>- Central Canteen<br>Each hall has separate menus for Breakfast, Lunch, Snacks and Dinner",
    "timing": "<b>Meal Timings and Booking Cutoffs:</b><br>- Breakfast: 7:00 - 9:00 AM (book before 6:30 AM)<br>- Lunch: 12:00 - 2:00 PM (book before 11:00 AM)<br>- Snacks: 4:30 - 6:00 PM (book before 3:30 PM)<br>- Dinner: 7:30 - 9:30 PM (book before 6:30 PM)<br><br>Past dates cannot be selected for booking.",
};

function toggleChat() {
    chatOpen = !chatOpen;
    var popup = document.getElementById('chatbot-popup');
    var icon = document.getElementById('chat-icon');
    var badge = document.getElementById('chat-badge');
    popup.style.display = chatOpen ? 'block' : 'none';
    icon.className = chatOpen ? 'fas fa-times' : 'fas fa-robot';
    if (badge) badge.style.display = 'none';
}

function askQuestion(q) {
    document.getElementById('chat-input').value = q;
    sendChat();
}

function sendChat() {
    var input = document.getElementById('chat-input');
    var msg = input.value.trim();
    if (!msg) return;
    input.value = '';

    var messages = document.getElementById('chat-messages');
    messages.innerHTML += '<div style="display:flex;justify-content:flex-end;"><div style="background:linear-gradient(135deg,#1a56db,#4f46e5);color:#fff;border-radius:14px 14px 4px 14px;padding:10px 14px;max-width:80%;font-size:0.875rem;">' + escapeHtml(msg) + '</div></div>';

    setTimeout(function() {
        var response = getBotResponse(msg.toLowerCase());
        messages.innerHTML += '<div style="display:flex;align-items:flex-start;gap:8px;"><div style="width:28px;height:28px;border-radius:50%;background:linear-gradient(135deg,#1a56db,#7c3aed);color:#fff;display:flex;align-items:center;justify-content:center;font-size:0.8rem;flex-shrink:0;"><i class="fas fa-robot"></i></div><div style="background:#fff;border-radius:14px 14px 14px 4px;padding:12px 14px;max-width:82%;box-shadow:0 2px 8px rgba(0,0,0,0.08);font-size:0.82rem;color:#1e293b;line-height:1.6;">' + response + '</div></div>';
        messages.scrollTop = messages.scrollHeight;
    }, 350);

    messages.scrollTop = messages.scrollHeight;
}

function getBotResponse(q) {
    if (q.includes('book') || q.includes('meal')) return knowledgeBase['book a meal'];
    if (q.includes('track') || q.includes('order')) return knowledgeBase['track'];
    if (q.includes('invoice') || q.includes('bill') || q.includes('pay')) return knowledgeBase['invoice'];
    if (q.includes('caterer') || q.includes('add menu') || q.includes('manage')) return knowledgeBase['caterer'];
    if (q.includes('menu') || q.includes('food') || q.includes('today')) return knowledgeBase['menu'];
    if (q.includes('demo') || q.includes('credential') || q.includes('login') || q.includes('password')) return knowledgeBase['demo'];
    if (q.includes('deliver') || q.includes('location') || q.includes('map') || q.includes('track')) return knowledgeBase['delivery'];
    if (q.includes('register') || q.includes('sign up')) return knowledgeBase['register'];
    if (q.includes('hall') || q.includes('mess')) return knowledgeBase['hall'];
    if (q.includes('time') || q.includes('when') || q.includes('timing')) return knowledgeBase['timing'];
    if (q.includes('hi') || q.includes('hello') || q.includes('hey')) return 'Hello! I\'m here to help. You can ask me about booking meals, tracking orders, invoices, menus, or type "timings" to see meal schedules.';
    if (q.includes('thank')) return 'You\'re welcome! Let me know if you need anything else.';
    if (q.includes('help')) return 'Sure! Here\'s what I can help with:<br>- <b>Booking a meal</b> - ask "how to book"<br>- <b>Tracking orders</b> - ask "track order"<br>- <b>Invoices</b> - ask "invoice"<br>- <b>Menus</b> - ask "view menu"<br>- <b>Meal timings</b> - ask "timings"';
    return 'I\'m not sure about that. Try asking:<br>- "How do I book a meal?"<br>- "What are the meal timings?"<br>- "How do I track my order?"<br>- "How do invoices work?"';
}

function escapeHtml(text) {
    return text.replace(/[&<>"']/g, function(m) {
        return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[m];
    });
}
</script>

<script>
    // Smooth page transitions
    document.addEventListener('DOMContentLoaded', function () {
        document.body.style.opacity = '0';
        document.body.style.transition = 'opacity 0.3s ease';
        requestAnimationFrame(function () {
            document.body.style.opacity = '1';
        });

        // Animate stat cards one by one
        var statCards = document.querySelectorAll('.stat-card');
        statCards.forEach(function (card, i) {
            card.style.opacity = '0';
            card.style.transform = 'translateY(20px)';
            card.style.transition = 'opacity 0.4s ease, transform 0.4s ease';
            setTimeout(function () {
                card.style.opacity = '1';
                card.style.transform = 'translateY(0)';
            }, 100 + i * 100);
        });
    });
</script>
</body>

</html>