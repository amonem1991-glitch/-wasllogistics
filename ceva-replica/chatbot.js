// =====================================================
// WASL LOGISTICS — Customer Support Chatbot
// =====================================================
// Add this to all pages for instant customer support
// =====================================================

(function() {
  'use strict';

  // Chatbot configuration
  var CONFIG = {
    botName: 'Wasl Assistant',
    companyName: 'Wasl Logistics',
    email: 'info@wasllogistics.com',
    workingHours: '24/7',
    primaryColor: '#0891b2',
    secondaryColor: '#0f172a'
  };

  // Common questions and answers
  var FAQ = {
    'hello': {
      keywords: ['hello', 'hi', 'hey', 'greetings', 'start'],
      answer: 'Hello! 👋 Welcome to Wasl Logistics! How can I help you today?\n\nI can assist you with:\n• Getting a quote\n• Tracking shipments\n• Our services\n• Contact information'
    },
    'quote': {
      keywords: ['quote', 'price', 'cost', 'rate', 'pricing', 'how much'],
      answer: 'I\'d be happy to help you get a quote! 📋\n\nFor instant quotes, visit:\n🔗 https://wasllogistics.com/quote.html\n\nOr tell me:\n• Origin & destination\n• Shipment weight/size\n• Preferred mode (Air/Ocean/Ground)'
    },
    'track': {
      keywords: ['track', 'tracking', 'where', 'shipment', 'status', 'location'],
      answer: 'Track your shipment in real-time! 📍\n\n🔗 https://wasllogistics.com/tracking.html\n\nEnter your tracking number (e.g., AE260521001) to see live updates.'
    },
    'services': {
      keywords: ['service', 'services', 'offer', 'provide', 'what do'],
      answer: 'We offer comprehensive logistics services: 🚀\n\n✈️ Air Freight - Fast & reliable\n🚢 Ocean Freight - Cost-effective\n🚛 Ground & Rail - Regional delivery\n📦 Contract Logistics - Warehousing\n🛃 Customs Brokerage - Hassle-free clearance\n\nLearn more: https://wasllogistics.com/services.html'
    },
    'contact': {
      keywords: ['contact', 'call', 'email', 'phone', 'reach', 'support'],
      answer: 'Get in touch with us! 📞\n\n📧 Email: info@wasllogistics.com\n🌐 Website: https://wasllogistics.com\n📍 Location: Dubai, UAE\n\nWe\'re available 24/7!'
    },
    'countries': {
      keywords: ['country', 'countries', 'where', 'which place', 'network'],
      answer: 'We serve 170+ countries worldwide! 🌍\n\nFrom Dubai to anywhere - we\'ve got you covered. Our global network ensures your shipment reaches its destination safely and on time.'
    },
    'time': {
      keywords: ['time', 'long', 'days', 'delivery', 'how long', 'duration'],
      answer: 'Delivery times vary by mode: ⏱️\n\n✈️ Air Freight: 1-5 days\n🚢 Ocean Freight: 15-45 days\n🚛 Ground: 3-10 days (regional)\n\nFor exact timing, get a quote with your specific route!'
    },
    'about': {
      keywords: ['about', 'company', 'who', 'wasl', 'business'],
      answer: 'Wasl Logistics FZCO is a Dubai-based freight forwarder! 🇦🇪\n\n✅ 170+ countries network\n✅ 50K+ shipments/year\n✅ 99.2% on-time delivery\n✅ 24/7 dedicated support\n\nLearn more: https://wasllogistics.com/about.html'
    },
    'thank': {
      keywords: ['thank', 'thanks', 'appreciate', 'helpful'],
      answer: 'You\'re welcome! 😊 Is there anything else I can help you with?\n\nFeel free to ask about quotes, tracking, services, or anything else!'
    },
    'bye': {
      keywords: ['bye', 'goodbye', 'exit', 'quit', 'end'],
      answer: 'Thank you for chatting with Wasl Logistics! 👋\n\nHave a great day! Feel free to return anytime you need assistance.\n\n📧 info@wasllogistics.com\n🌐 wasllogistics.com'
    },
    'human': {
      keywords: ['human', 'person', 'agent', 'representative', 'real', 'support'],
      answer: 'I\'d be happy to connect you with our team! 👨‍💼\n\n📧 Email us: info@wasllogistics.com\n⏰ Response time: Within 24 hours\n\nFor urgent matters, please call our 24/7 support line.'
    }
  };

  var defaultAnswer = 'Thanks for your message! 😊\n\nFor specific inquiries, please:\n• Get a quote: https://wasllogistics.com/quote.html\n• Track shipment: https://wasllogistics.com/tracking.html\n• Email us: info@wasllogistics.com\n\nIs there anything else I can help with?';

  // Create chatbot HTML
  function createChatbot() {
    var html = `
      <div id="wasl-chatbot-container" style="display:none;">
        <div id="wasl-chatbot-window" style="position:fixed;bottom:80px;right:20px;width:350px;max-height:500px;background:#fff;border-radius:12px;box-shadow:0 4px 20px rgba(0,0,0,0.15);z-index:9999;font-family:'Inter',Arial,sans-serif;overflow:hidden;display:flex;flex-direction:column;">
          <!-- Header -->
          <div id="wasl-chatbot-header" style="background:linear-gradient(135deg,${CONFIG.primaryColor},${CONFIG.secondaryColor});color:#fff;padding:16px;display:flex;align-items:center;justify-content:space-between;">
            <div style="display:flex;align-items:center;gap:10px;">
              <div style="width:36px;height:36px;background:#fff;border-radius:50%;display:flex;align-items:center;justify-content:center;color:${CONFIG.primaryColor};font-size:20px;">🤖</div>
              <div>
                <div style="font-weight:700;font-size:14px;">${CONFIG.botName}</div>
                <div style="font-size:11px;opacity:0.9;">${CONFIG.companyName} • ${CONFIG.workingHours}</div>
              </div>
            </div>
            <button id="wasl-chatbot-minimize" style="background:none;border:none;color:#fff;font-size:20px;cursor:pointer;padding:4px;">−</button>
          </div>
          
          <!-- Messages -->
          <div id="wasl-chatbot-messages" style="flex:1;overflow-y:auto;padding:16px;background:#f8fafc;min-height:300px;">
            <div class="wasl-chat-message bot" style="margin-bottom:12px;">
              <div style="background:#fff;padding:12px;border-radius:12px;border-top-left-radius:4px;box-shadow:0 1px 3px rgba(0,0,0,0.1);font-size:13px;line-height:1.5;color:#1e293b;">
                Hello! 👋 Welcome to Wasl Logistics! How can I help you today?
              </div>
            </div>
          </div>
          
          <!-- Input -->
          <div id="wasl-chatbot-input-container" style="padding:12px;background:#fff;border-top:1px solid #e2e8f0;display:flex;gap:8px;">
            <input id="wasl-chatbot-input" type="text" placeholder="Type your message..." style="flex:1;padding:10px 12px;border:1.5px solid #e2e8f0;border-radius:8px;font-size:13px;outline:none;" />
            <button id="wasl-chatbot-send" style="background:${CONFIG.primaryColor};color:#fff;border:none;border-radius:8px;padding:10px 16px;cursor:pointer;font-weight:600;font-size:13px;">Send</button>
          </div>
        </div>
      </div>
      
      <!-- Chat Button -->
      <button id="wasl-chatbot-button" style="position:fixed;bottom:20px;right:20px;width:60px;height:60px;background:linear-gradient(135deg,${CONFIG.primaryColor},${CONFIG.secondaryColor});border:none;border-radius:50%;box-shadow:0 4px 20px rgba(8,145,178,0.4);cursor:pointer;z-index:9999;display:flex;align-items:center;justify-content:center;font-size:28px;color:#fff;transition:transform 0.2s;" onclick="document.getElementById('wasl-chatbot-button').style.transform='scale(0.9)';setTimeout(()=>document.getElementById('wasl-chatbot-button').style.transform='scale(1)',150)">💬</button>
    `;
    
    document.body.insertAdjacentHTML('beforeend', html);
  }

  // Add message to chat
  function addMessage(text, isBot) {
    var messagesDiv = document.getElementById('wasl-chatbot-messages');
    var messageDiv = document.createElement('div');
    messageDiv.className = 'wasl-chat-message ' + (isBot ? 'bot' : 'user');
    messageDiv.style.cssText = 'margin-bottom:12px;' + (isBot ? '' : 'display:flex;justify-content:flex-end;');
    
    messageDiv.innerHTML = `
      <div style="background:${isBot ? '#fff' : '${CONFIG.primaryColor}'};padding:12px;border-radius:12px;${isBot ? 'border-top-left-radius:4px;box-shadow:0 1px 3px rgba(0,0,0,0.1);' : 'border-top-right-radius:4px;color:#fff;'}font-size:13px;line-height:1.5;color:${isBot ? '#1e293b' : '#fff'};white-space:pre-wrap;">${text}</div>
    `;
    
    messagesDiv.appendChild(messageDiv);
    messagesDiv.scrollTop = messagesDiv.scrollHeight;
  }

  // Find best answer
  function findAnswer(input) {
    input = input.toLowerCase();
    
    for (var key in FAQ) {
      var faq = FAQ[key];
      for (var i = 0; i < faq.keywords.length; i++) {
        if (input.indexOf(faq.keywords[i]) >= 0) {
          return faq.answer;
        }
      }
    }
    
    return defaultAnswer;
  }

  // Send message
  function sendMessage() {
    var input = document.getElementById('wasl-chatbot-input');
    var text = input.value.trim();
    
    if (!text) return;
    
    // Add user message
    addMessage(text, false);
    
    // Clear input
    input.value = '';
    
    // Bot response (with delay for natural feel)
    setTimeout(function() {
      var answer = findAnswer(text);
      addMessage(answer, true);
    }, 600);
  }

  // Toggle chatbot
  function toggleChatbot() {
    var container = document.getElementById('wasl-chatbot-container');
    var button = document.getElementById('wasl-chatbot-button');
    
    if (container.style.display === 'none' || !container.style.display) {
      container.style.display = 'block';
      button.style.display = 'none';
    } else {
      container.style.display = 'none';
      button.style.display = 'flex';
    }
  }

  // Initialize chatbot
  function init() {
    createChatbot();
    
    // Event listeners
    document.getElementById('wasl-chatbot-button').addEventListener('click', toggleChatbot);
    document.getElementById('wasl-chatbot-minimize').addEventListener('click', toggleChatbot);
    document.getElementById('wasl-chatbot-send').addEventListener('click', sendMessage);
    document.getElementById('wasl-chatbot-input').addEventListener('keypress', function(e) {
      if (e.key === 'Enter') sendMessage();
    });
  }

  // Load chatbot when page is ready
  if (document.readyState === 'complete') {
    init();
  } else {
    window.addEventListener('load', init);
  }
})();
