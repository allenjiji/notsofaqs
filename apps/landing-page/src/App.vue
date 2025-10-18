<template>
  <div id="app">
    <!-- Navigation -->
    <nav class="navbar">
      <div class="nav-container">
        <div class="nav-logo">
          <h2>AskAway</h2>
        </div>
        <div class="nav-links">
          <a href="#features" class="nav-link">Features</a>
          <a href="#pricing" class="nav-link">Pricing</a>
          <a href="#contact" class="nav-link">Contact</a>
          <a href="http://admin.localhost.localdomain:3000" class="nav-link nav-cta">Admin Dashboard</a>
        </div>
      </div>
    </nav>

    <!-- Hero Section -->
    <section class="hero">
      <div class="hero-container">
        <div class="hero-content">
          <h1 class="hero-title">
            Transform Your Customer Support with
            <span class="gradient-text">AI-Powered FAQs</span>
          </h1>
          <p class="hero-description">
            Get instant, accurate answers to customer questions with our intelligent FAQ platform.
            Reduce support tickets and improve customer satisfaction.
          </p>
          <div class="hero-buttons">
            <a href="http://demo.localhost.localdomain:3000/ask" class="btn btn-primary">
              Try Demo Chat
            </a>
            <a href="http://demo.localhost.localdomain:3000/manage" class="btn btn-secondary">
              View Dashboard
            </a>
          </div>
        </div>
        <div class="hero-image">
          <div class="chat-preview">
            <div class="chat-header">
              <div class="chat-avatar"></div>
              <div class="chat-info">
                <h4>AI Assistant</h4>
                <span class="status">Online</span>
              </div>
            </div>
            <div class="chat-messages">
              <div class="message user">How do I reset my password?</div>
              <div class="message ai">
                To reset your password, click on "Forgot Password" on the login page,
                enter your email address, and follow the instructions in the email you receive.
              </div>
              <div class="message user">What are your business hours?</div>
              <div class="message ai">
                We're open Monday through Friday, 9 AM to 6 PM EST.
                Our support team is available 24/7 for urgent issues.
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- Features Section -->
    <section id="features" class="features">
      <div class="container">
        <h2 class="section-title">Why Choose AskAway?</h2>
        <div class="features-grid">
          <div class="feature-card">
            <div class="feature-icon">🤖</div>
            <h3>AI-Powered Responses</h3>
            <p>Advanced AI technology provides accurate, contextual answers to customer questions instantly.</p>
          </div>
          <div class="feature-card">
            <div class="feature-icon">⚡</div>
            <h3>Lightning Fast</h3>
            <p>Get answers in milliseconds. No more waiting for support agents or searching through documentation.</p>
          </div>
          <div class="feature-card">
            <div class="feature-icon">🎯</div>
            <h3>Multi-Tenant</h3>
            <p>Perfect for agencies and enterprises. Each client gets their own isolated knowledge base.</p>
          </div>
          <div class="feature-card">
            <div class="feature-icon">🔧</div>
            <h3>Easy Integration</h3>
            <p>Simple widget integration. Add to any website with just a few lines of code.</p>
          </div>
          <div class="feature-card">
            <div class="feature-icon">📊</div>
            <h3>Analytics Dashboard</h3>
            <p>Track usage, popular questions, and customer satisfaction with detailed analytics.</p>
          </div>
          <div class="feature-card">
            <div class="feature-icon">🔒</div>
            <h3>Secure & Reliable</h3>
            <p>Enterprise-grade security with 99.9% uptime guarantee and data encryption.</p>
          </div>
        </div>
      </div>
    </section>

    <!-- Demo Section -->
    <section class="demo">
      <div class="container">
        <h2 class="section-title">Try It Live</h2>
        <p class="section-description">
          Experience AskAway in action with our interactive demo
        </p>
        <div class="demo-grid">
          <div class="demo-card">
            <h3>Customer Chat</h3>
            <p>See how customers interact with your AI assistant</p>
            <a href="http://demo.localhost.localdomain:3000/ask" class="btn btn-primary">
              Open Demo Chat
            </a>
          </div>
          <div class="demo-card">
            <h3>Admin Dashboard</h3>
            <p>Manage your knowledge base and view analytics</p>
            <a href="http://admin.localhost.localdomain:3000" class="btn btn-primary">
              Open Admin Panel
            </a>
          </div>
          <div class="demo-card">
            <h3>Tenant Dashboard</h3>
            <p>Configure your chat widget and manage content</p>
            <a href="http://demo.localhost.localdomain:3000/manage" class="btn btn-primary">
              Open Tenant Panel
            </a>
          </div>
        </div>
      </div>
    </section>

    <!-- Footer -->
    <footer class="footer">
      <div class="container">
        <div class="footer-content">
          <div class="footer-section">
            <h3>AskAway</h3>
            <p>AI-powered FAQ platform for modern businesses</p>
          </div>
          <div class="footer-section">
            <h4>Quick Links</h4>
            <ul>
              <li><a href="http://demo.localhost.localdomain:3000/ask">Demo Chat</a></li>
              <li><a href="http://admin.localhost.localdomain:3000">Admin Dashboard</a></li>
              <li><a href="http://demo.localhost.localdomain:3000/manage">Tenant Dashboard</a></li>
            </ul>
          </div>
          <div class="footer-section">
            <h4>API</h4>
            <ul>
              <li><a href="http://localhost:3000/api/v1/health">Health Check</a></li>
              <li><a href="http://localhost:8000/docs">API Documentation</a></li>
              <li><a href="http://localhost:6333/dashboard">Qdrant Dashboard</a></li>
            </ul>
          </div>
        </div>
        <div class="footer-bottom">
          <p>&copy; 2024 AskAway. All rights reserved.</p>
        </div>
      </div>
    </footer>
  </div>
</template>

<script>
export default {
  name: 'App',
  mounted() {
    // Smooth scrolling for anchor links
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
      anchor.addEventListener('click', function (e) {
        e.preventDefault()
        const target = document.querySelector(this.getAttribute('href'))
        if (target) {
          target.scrollIntoView({
            behavior: 'smooth',
            block: 'start'
          })
        }
      })
    })
  }
}
</script>
