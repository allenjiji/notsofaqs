<template>
  <div id="app" class="min-h-screen bg-md-background">
    <!-- Header -->
    <header class="bg-md-background/80 backdrop-blur-sm border-b border-md-outline/20 sticky top-0 z-50">
      <div class="max-w-7xl mx-auto px-6 lg:px-12">
        <div class="flex items-center justify-between h-16 lg:h-20">
          <div class="flex items-center gap-3">
            <h1 class="text-xl lg:text-2xl font-display font-semibold text-md-on-background">askaway</h1>
          </div>

          <nav class="hidden md:flex items-center gap-8">
            <a href="#how-it-works" class="md-btn-text text-sm" data-clarity-track="navigation">How It Works</a>
            <a href="#use-cases" class="md-btn-text text-sm" data-clarity-track="navigation">Use Cases</a>
            <a href="#benefits" class="md-btn-text text-sm" data-clarity-track="navigation">Benefits</a>
            <a href="#waitlist" class="md-btn-text text-sm" data-clarity-track="cta">Join Waitlist</a>
          </nav>

          <div class="flex items-center gap-3">
            <a href="#waitlist" class="md-btn-filled text-sm" data-clarity-track="cta">Join Waitlist</a>
          </div>
        </div>
      </div>
    </header>

    <!-- Hero Section -->
    <section id="hero" class="bg-md-background relative overflow-hidden">
      <!-- Organic Blur Shapes -->
      <div class="md-blur-shape w-96 h-96 bg-md-primary -top-32 -right-32 opacity-20"></div>
      <div class="md-blur-shape w-80 h-80 bg-md-tertiary top-1/3 -left-24 opacity-15"></div>
      
      <div class="max-w-7xl mx-auto px-6 lg:px-12 py-12 lg:py-20 relative z-10">
        <div class="grid lg:grid-cols-2 gap-12 lg:gap-16 items-center">
          <!-- Left: Typography -->
          <div class="space-y-6 lg:space-y-8">
            <div class="inline-flex items-center gap-3 bg-md-secondary-container rounded-full px-4 py-2">
              <span class="w-2 h-2 bg-md-primary rounded-full"></span>
              <span class="text-xs font-medium text-md-on-secondary-container">Limited Access • First Cohort</span>
            </div>
              
            <h1 class="text-4xl lg:text-5xl font-medium text-md-on-background leading-tight">
              Better customer experience<br />
              in a whole new<br />
              <span class="text-md-primary">way</span>
            </h1>
              
            <p class="text-lg lg:text-xl text-md-on-surface-variant max-w-2xl leading-relaxed">
              Turn your static content into an interactive knowledge engine. Let users ask questions directly and get the answers they need instantly.
            </p>
            
            <p class="text-sm font-medium text-md-primary bg-md-primary/10 inline-block px-3 py-1 rounded-md">
              Rolling out to a few people initially. Join now to secure your spot.
            </p>

            <div class="flex flex-col sm:flex-row gap-4">
              <a href="#waitlist" class="md-btn-filled text-base py-4 px-8 text-center" data-clarity-track="cta" data-clarity-location="hero">
                Join Waitlist
              </a>
              <a href="#how-it-works" class="md-btn-outlined text-base py-4 px-8 text-center" data-clarity-track="navigation">
                How It Works
              </a>
            </div>

            <div class="flex flex-wrap items-center gap-6 text-sm font-normal text-md-on-surface-variant">
              <div class="flex items-center gap-2">
                <div class="w-1.5 h-1.5 bg-md-primary rounded-full"></div>
                <span>No credit card required</span>
              </div>
              <div class="flex items-center gap-2">
                <div class="w-1.5 h-1.5 bg-md-primary rounded-full"></div>
                <span>Early access</span>
              </div>
            </div>
          </div>

          <!-- Right: Illustration -->
          <div class="relative h-96 lg:h-[500px] flex items-center justify-center">
            <img src="./assets/undraw_notebook.svg" alt="Askaway Illustration" class="w-full h-full object-contain relative z-10 drop-shadow-xl" />
            <!-- Blur Backdrops -->
             <div class="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-3/4 h-3/4 bg-md-secondary-container/30 rounded-full blur-3xl -z-10"></div>
          </div>
        </div>
      </div>
    </section>

    <!-- Traction Section -->
    <section class="bg-md-background py-8 lg:py-12 border-y border-md-outline/10">
      <div class="max-w-7xl mx-auto px-6 lg:px-12">
        <div class="bg-md-surface-container/50 rounded-md-3xl p-8 lg:p-12">
          <div class="grid grid-cols-2 lg:grid-cols-4 gap-6 lg:gap-8">
            <div class="text-center">
              <div class="text-3xl lg:text-4xl font-medium mb-2 text-md-primary">Q&A</div>
              <div class="text-sm font-normal text-md-on-surface-variant">over Chat</div>
            </div>
            <div class="text-center">
              <div class="text-3xl lg:text-4xl font-medium mb-2 text-md-primary">Direct</div>
              <div class="text-sm font-normal text-md-on-surface-variant">Answers</div>
            </div>
            <div class="text-center">
              <div class="text-3xl lg:text-4xl font-medium mb-2 text-md-primary">Zero</div>
              <div class="text-sm font-normal text-md-on-surface-variant">Friction</div>
            </div>
            <div class="text-center">
              <div class="text-3xl lg:text-4xl font-medium mb-2 text-md-primary">Instant</div>
              <div class="text-sm font-normal text-md-on-surface-variant">Insights</div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- Use Cases Section (Moved Up) -->
    <section id="use-cases" class="bg-md-background py-16 lg:py-24 relative overflow-hidden">
        <div class="max-w-7xl mx-auto px-6 lg:px-12 relative z-10">
          <div class="mb-12 lg:mb-16 text-center">
            <h2 class="text-3xl lg:text-4xl font-medium text-md-on-background mb-4 leading-tight">
              Designed for every need
            </h2>
            <p class="text-lg text-md-on-surface-variant max-w-2xl mx-auto">
              From easy integration to specialized institutional knowledge, askaway adapts to you..
            </p>
          </div>
  
          <div class="grid md:grid-cols-3 gap-8 lg:gap-12">
            <!-- Any Website -->
            <div class="group p-8 rounded-md-2xl bg-md-surface-container-low border-none hover:bg-[#dbd4e0] transition-colors duration-300" data-clarity-use-case="any-website">
              <div class="w-16 h-16 bg-md-on-surface/5 rounded-2xl flex items-center justify-center mx-auto mb-6 text-md-primary group-hover:scale-110 transition-transform duration-300">
                 <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M21 12a9 9 0 01-9 9m9-9a9 9 0 00-9-9m9 9H3m9 9a9 9 0 01-9-9m9 9c1.657 0 3-4.03 3-9s-1.343-9-3-9m0 18c-1.657 0-3-4.03-3-9s1.343-9 3-9m-9 9a9 9 0 019-9" />
                 </svg>
              </div>
              <h3 class="text-xl font-medium mb-3 text-md-on-surface text-center">Any Website</h3>
              <p class="text-md-on-surface-variant leading-relaxed text-center">
                Plug askaway into any website. Users get more than just FAQs—they get direct, precise answers from your comprehensive knowledge base.
              </p>
            </div>
  
            <!-- Institutions -->
            <div class="group p-8 rounded-md-2xl bg-md-surface-container-low border-none hover:bg-[#dbd4e0] transition-colors duration-300" data-clarity-use-case="institutions">
              <div class="w-16 h-16 bg-md-on-surface/5 rounded-2xl flex items-center justify-center mx-auto mb-6 text-md-primary group-hover:scale-110 transition-transform duration-300">
                 <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />
                 </svg>
              </div>
              <h3 class="text-xl font-medium mb-3 text-md-on-surface text-center">Institutions</h3>
              <p class="text-md-on-surface-variant leading-relaxed text-center">
                Ideal for hospitals and colleges. Handle dynamic inquiries like "Is Dr. Smith available today?" with real-time accuracy and availability tracking.
              </p>
            </div>
  
            <!-- Restaurants -->
            <div class="group p-8 rounded-md-2xl bg-md-surface-container-low border-none hover:bg-[#dbd4e0] transition-colors duration-300" data-clarity-use-case="restaurants">
               <div class="w-16 h-16 bg-md-on-surface/5 rounded-2xl flex items-center justify-center mx-auto mb-6 text-md-primary group-hover:scale-110 transition-transform duration-300">
                 <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2" />
                 </svg>
               </div>
              <h3 class="text-xl font-medium mb-3 text-md-on-surface text-center">Restaurants</h3>
              <p class="text-md-on-surface-variant leading-relaxed text-center">
                An extended, interactive menu. Guests can ask, "What's the best spicy Indian dish for me?" and get personalized recommendations.
              </p>
            </div>
          </div>
        </div>
      </section>

    <!-- How It Works Section -->
    <section id="how-it-works" class="bg-md-surface-container/30 py-16 lg:py-24 relative overflow-hidden">
      <!-- Organic Blur Shapes -->
      <div class="md-blur-shape w-96 h-96 bg-md-secondary-container -bottom-32 -left-32 opacity-20"></div>

      <div class="max-w-7xl mx-auto px-6 lg:px-12 relative z-10">
        <div class="mb-12 lg:mb-16 text-center">
          <h2 class="text-3xl lg:text-4xl font-medium text-md-on-background mb-4 leading-tight">
            How it works
          </h2>
          <p class="text-lg text-md-on-surface-variant max-w-2xl mx-auto">
            Simple setup, powerful insights. Get started in minutes.
          </p>
        </div>

        <div class="grid md:grid-cols-3 gap-8 lg:gap-12">
          <div class="md-card-interactive text-center">
            <div class="w-16 h-16 bg-md-primary rounded-full flex items-center justify-center mx-auto mb-6">
              <span class="text-2xl font-medium text-md-on-primary">1</span>
            </div>
            <h3 class="text-xl font-medium mb-3 text-md-on-surface">Curate Knowledge</h3>
            <p class="text-md-on-surface-variant leading-relaxed">
              Connect your existing documentation, FAQs, and help articles. We build a smart index of your knowledge.
            </p>
          </div>

          <div class="md-card-interactive text-center">
             <div class="w-16 h-16 bg-md-primary rounded-full flex items-center justify-center mx-auto mb-6">
              <span class="text-2xl font-medium text-md-on-primary">2</span>
            </div>
            <h3 class="text-xl font-medium mb-3 text-md-on-surface">Enable Discovery</h3>
            <p class="text-md-on-surface-variant leading-relaxed">
              Users ask questions in their own words. Your knowledge base responds instantly with accurate answers.
            </p>
          </div>

          <div class="md-card-interactive text-center">
             <div class="w-16 h-16 bg-md-primary rounded-full flex items-center justify-center mx-auto mb-6">
              <span class="text-2xl font-medium text-md-on-primary">3</span>
            </div>
            <h3 class="text-xl font-medium mb-3 text-md-on-surface">Uncover Gaps</h3>
            <p class="text-md-on-surface-variant leading-relaxed">
              See every question asked. Identify what's missing using the valuable insights the product delivers.
            </p>
          </div>
        </div>
      </div>
    </section>

    <!-- Benefits Section -->
    <section id="benefits" class="bg-md-background py-16 lg:py-24 relative overflow-hidden">
      <div class="max-w-7xl mx-auto px-6 lg:px-12 relative z-10">
        <div class="mb-12 lg:mb-16 text-center">
          <h2 class="text-3xl lg:text-4xl font-medium text-md-on-background mb-4 leading-tight">
            The value you get
          </h2>
          <p class="text-lg text-md-on-surface-variant max-w-2xl mx-auto">
            Understand your customers without talking to them.
          </p>
          </div>

        <!-- Key Differentiator: Q&A vs Chat -->
        <div class="mb-16 lg:mb-20">
          <div class="bg-md-primary rounded-md-3xl p-8 lg:p-12 text-md-on-primary">
            <div class="grid lg:grid-cols-[1fr_1.5fr] gap-8 lg:gap-12 items-start">
              <div>
                <h3 class="text-2xl lg:text-3xl font-medium mb-3">Why choose askaway</h3>
                <p class="text-lg opacity-90 mb-6">
                  Everything you need to understand your customers.
                </p>
                <a href="#waitlist" class="inline-flex items-center bg-md-on-primary text-md-primary rounded-full px-6 py-3 font-medium transition-all duration-md-standard ease-md-standard hover:bg-md-on-primary/90 active:scale-95" data-clarity-track="cta" data-clarity-location="benefits">
                  Join Waitlist
                </a>
              </div>
              <div class="space-y-4">
                <div class="bg-md-on-primary/10 rounded-md-lg p-6 backdrop-blur-sm">
                  <div class="flex items-start gap-4">
                    <svg class="w-6 h-6 text-md-on-primary flex-shrink-0 mt-1" fill="currentColor" viewBox="0 0 20 20">
                      <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" />
                    </svg>
                    <div>
                      <h4 class="font-medium text-md-on-primary mb-2">Q&A, Not Chat</h4>
                      <p class="text-sm text-md-on-primary/80 leading-relaxed">
                        askaway works like a search engine—a direct question-and-answer interface. Users ask questions and get immediate, definitive answers.
                      </p>
                    </div>
                  </div>
                </div>
                 <!-- Added Highlight: Weekly Reports -->
                 <div class="bg-md-on-primary/10 rounded-md-lg p-6 backdrop-blur-sm">
                  <div class="flex items-start gap-4">
                    <svg class="w-6 h-6 text-md-on-primary flex-shrink-0 mt-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2" />
                    </svg>
                    <div>
                      <h4 class="font-medium text-md-on-primary mb-2">Weekly Reports & Visitor Insights</h4>
                      <p class="text-sm text-md-on-primary/80 leading-relaxed">
                         Get reports on how customers are interacting. Gain insights from random visitors—know what they are looking for before they even sign up.
                      </p>
                    </div>
                  </div>
                </div>
                 <!-- Added Highlight: Open Q&A -->
                 <div class="bg-md-on-primary/10 rounded-md-lg p-6 backdrop-blur-sm">
                  <div class="flex items-start gap-4">
                    <svg class="w-6 h-6 text-md-on-primary flex-shrink-0 mt-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 10h.01M12 10h.01M16 10h.01M9 16H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-5l-5 5v-5z" />
                    </svg>
                    <div>
                      <h4 class="font-medium text-md-on-primary mb-2">Ask Anything</h4>
                      <p class="text-sm text-md-on-primary/80 leading-relaxed">
                        Let users ask whatever they want. Identify gaps in your service or product simply by seeing what questions remain unanswered.
                      </p>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- CTA Section with Waitlist Form -->
    <section id="waitlist" class="bg-md-primary text-md-on-primary py-16 lg:py-24 relative overflow-hidden">
      <div class="max-w-4xl mx-auto px-6 lg:px-12 relative z-10">
        <div class="bg-gradient-to-r from-md-primary to-md-primary/90 rounded-md-3xl p-8 lg:p-12">
          <div class="text-center mb-8">
            <h2 class="text-3xl lg:text-4xl font-medium mb-4 leading-tight">Ready to get started?</h2>
            <p class="text-lg mb-8 opacity-90">Join the first cohort of users.</p>
          </div>

          <form @submit.prevent="submitWaitlist" class="flex flex-col sm:flex-row gap-4 max-w-2xl mx-auto" data-clarity-track="form">
            <input
              id="email"
              v-model="waitlistEmail"
              type="email"
              required
              placeholder="Enter your email"
              class="flex-1 bg-md-on-primary/20 backdrop-blur-sm text-md-on-primary rounded-full px-6 py-4 h-14 font-normal border border-md-on-primary/30 focus:outline-none focus:border-md-on-primary focus:bg-md-on-primary/30 transition-all duration-md-fast placeholder:text-md-on-primary/60"
              :disabled="isSubmitting"
              data-clarity-track="email_input"
            />
            <button
              type="submit"
              :disabled="isSubmitting || !waitlistEmail.trim()"
              class="bg-md-on-primary text-md-primary rounded-full px-8 py-4 font-medium whitespace-nowrap transition-all duration-md-standard ease-md-standard hover:bg-md-on-primary/90 active:bg-md-on-primary/80 active:scale-95 shadow-md hover:shadow-lg disabled:opacity-50 disabled:cursor-not-allowed"
            >
              <span v-if="isSubmitting" class="flex items-center justify-center gap-2">
                <svg class="w-4 h-4 animate-spin" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" />
                </svg>
                Joining...
              </span>
              <span v-else>Subscribe</span>
            </button>
          </form>

          <div v-if="waitlistMessage" :class="[
            'text-sm text-center p-4 rounded-md-lg mt-6 max-w-2xl mx-auto',
            waitlistSuccess ? 'bg-md-on-primary/20 text-md-on-primary' : 'bg-red-50/20 text-red-200'
          ]">
            {{ waitlistMessage }}
          </div>
        </div>
      </div>
    </section>

    <!-- Footer -->
    <footer class="bg-md-surface-container py-12 lg:py-16">
      <div class="max-w-7xl mx-auto px-6 lg:px-12">
        <div class="flex flex-col md:flex-row justify-between items-center gap-6">
            <div class="text-center md:text-left">
              <h3 class="text-xl font-display font-semibold text-md-on-surface mb-2">askaway</h3>
               <p class="font-normal text-md-on-surface-variant max-w-md">
                A <span class="font-extrabold">3AMSTUDIO</span> PRODUCT.
              </p>
            </div>
          
        </div>
      </div>
    </footer>
  </div>
</template>

<script>
import { ref, onMounted, onUnmounted } from 'vue'
import {
  trackPageView,
  trackCTAClick,
  trackNavigation,
  trackEmailInteraction,
  trackUseCaseView,
  trackWaitlistSubmitAttempt,
  trackWaitlistSignupSuccess,
  trackWaitlistSignupFailed,
  trackSectionView,
  trackScrollDepth,
  setupSectionTracking,
  setupScrollTracking,
  setupUseCaseTracking,
  setupNavigationTracking,
  setupEmailInputTracking,
} from './lib/clarity'

export default {
  name: 'App',
  setup() {
    const waitlistEmail = ref('')
    const isSubmitting = ref(false)
    const waitlistMessage = ref('')
    const waitlistSuccess = ref(false)
    const trackedSections = ref(new Set())
    
    let sectionObserver = null
    let useCaseObserver = null
    let cleanupFunctions = []

    const submitWaitlist = async () => {
      if (!waitlistEmail.value.trim() || isSubmitting.value) return

      // Track form submission attempt
      trackWaitlistSubmitAttempt(
        waitlistEmail.value.trim().length,
        !!waitlistEmail.value.trim()
      )

      isSubmitting.value = true
      waitlistMessage.value = ''

      try {
        const apiUrl = import.meta.env.VITE_API_URL || 'http://localhost:3000'
        const response = await fetch(`${apiUrl}/api/v1/waitlist/subscribe`, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            email: waitlistEmail.value.trim(),
          }),
        })

        if (!response.ok) {
          throw new Error('Failed to join waitlist')
        }

        waitlistSuccess.value = true
        waitlistMessage.value = 'Successfully joined the waitlist! We\'ll notify you when askaway is ready.'
        
        // Track successful conversion
        trackWaitlistSignupSuccess(waitlistEmail.value.trim())

        waitlistEmail.value = ''
      } catch (error) {
        console.error('Error joining waitlist:', error)
        waitlistSuccess.value = false
        waitlistMessage.value = 'Something went wrong. Please try again later.'
        
        // Track failed conversion
        trackWaitlistSignupFailed(error?.message || 'unknown_error')
      } finally {
        isSubmitting.value = false
      }
    }

    onMounted(() => {
      // Track page view
      trackPageView('landing_page')

      // Setup section tracking
      sectionObserver = setupSectionTracking(trackedSections.value, trackSectionView)

      // Setup scroll depth tracking
      const cleanupScroll = setupScrollTracking(trackScrollDepth)
      cleanupFunctions.push(cleanupScroll)

      // Setup navigation tracking
      const cleanupNavigation = setupNavigationTracking(trackNavigation, trackCTAClick)
      cleanupFunctions.push(cleanupNavigation)

      // Setup email input tracking
      const cleanupEmail = setupEmailInputTracking(trackEmailInteraction)
      cleanupFunctions.push(cleanupEmail)

      // Setup use case tracking
      useCaseObserver = setupUseCaseTracking(trackUseCaseView)
    })

    onUnmounted(() => {
      // Cleanup all observers and event listeners
      if (sectionObserver) {
        sectionObserver.disconnect()
      }
      if (useCaseObserver) {
        useCaseObserver.disconnect()
      }
      cleanupFunctions.forEach((cleanup) => cleanup())
      cleanupFunctions = []
    })

    return {
      waitlistEmail,
      isSubmitting,
      waitlistMessage,
      waitlistSuccess,
      submitWaitlist,
    }
  },
}
</script>
