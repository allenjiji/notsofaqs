/**
 * Microsoft Clarity Tracking Utility
 * 
 * Provides centralized tracking functions for Clarity analytics.
 * The Clarity script is loaded in index.html - this file handles event tracking.
 */

/**
 * Track a custom event to Clarity
 */
export const trackEvent = (eventName: string, eventData: Record<string, any> = {}) => {
  if (typeof window !== 'undefined' && (window as any).clarity) {
    (window as any).clarity('event', eventName, eventData)
  }
}

/**
 * Track page view
 */
export const trackPageView = (page: string = 'landing_page') => {
  trackEvent('page_view', {
    page,
    timestamp: new Date().toISOString(),
  })
}

/**
 * Track CTA click
 */
export const trackCTAClick = (location: string, type: string = 'button', ctaText: string = 'Join Waitlist') => {
  trackEvent('cta_clicked', {
    location,
    type,
    cta_text: ctaText,
  })
}

/**
 * Track navigation click
 */
export const trackNavigation = (destination: string) => {
  trackEvent('navigation_clicked', {
    destination,
    type: 'anchor_link',
  })
}

/**
 * Track email input interaction
 */
export const trackEmailInteraction = (action: 'focus' | 'blur' | 'input') => {
  trackEvent('email_input_interaction', {
    action,
  })
}

/**
 * Track use case view
 */
export const trackUseCaseView = (useCase: string) => {
  trackEvent('use_case_viewed', {
    use_case: useCase,
  })
}

/**
 * Track waitlist form submission attempt
 */
export const trackWaitlistSubmitAttempt = (emailLength: number, hasEmail: boolean) => {
  trackEvent('waitlist_form_submit_attempt', {
    email_length: emailLength,
    has_email: hasEmail,
  })
}

/**
 * Track successful waitlist signup
 */
export const trackWaitlistSignupSuccess = (email: string) => {
  const emailDomain = email.split('@')[1] || 'unknown'
  trackEvent('waitlist_signup_success', {
    email_domain: emailDomain,
  })
}

/**
 * Track failed waitlist signup
 */
export const trackWaitlistSignupFailed = (error: string) => {
  trackEvent('waitlist_signup_failed', {
    error: error || 'unknown_error',
  })
}

/**
 * Track section view
 */
export const trackSectionView = (sectionName: string, sectionId: string) => {
  trackEvent('section_viewed', {
    section: sectionName,
    section_id: sectionId,
  })
}

/**
 * Track scroll depth milestone
 */
export const trackScrollDepth = (depth: number, percentage: number) => {
  trackEvent('scroll_depth', {
    depth,
    percentage,
  })
}

/**
 * Setup section tracking using Intersection Observer
 * Returns cleanup function
 */
export const setupSectionTracking = (
  trackedSections: Set<string>,
  onSectionView: (sectionName: string, sectionId: string) => void
): IntersectionObserver | null => {
  const sections = [
    { id: 'hero', name: 'Hero Section' },
    { id: 'use-cases', name: 'Use Cases' },
    { id: 'how-it-works', name: 'How It Works' },
    { id: 'benefits', name: 'Benefits' },
    { id: 'waitlist', name: 'Waitlist Form' },
  ]

  const options = {
    root: null,
    rootMargin: '-20% 0px -20% 0px',
    threshold: 0.5,
  }

  const observer = new IntersectionObserver((entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting && !trackedSections.has(entry.target.id)) {
        const section = sections.find((s) => s.id === entry.target.id)
        if (section) {
          trackedSections.add(entry.target.id)
          onSectionView(section.name, section.id)
        }
      }
    })
  }, options)

  sections.forEach((section) => {
    const element = document.getElementById(section.id)
    if (element) {
      observer.observe(element)
    }
  })

  return observer
}

/**
 * Setup scroll depth tracking
 * Returns cleanup function
 */
export const setupScrollTracking = (
  onScrollMilestone: (depth: number, percentage: number) => void
): (() => void) => {
  let maxScroll = 0
  const milestones = [25, 50, 75, 90, 100]
  const trackedMilestones = new Set<number>()

  const handleScroll = () => {
    const scrollTop = window.pageYOffset || document.documentElement.scrollTop
    const scrollHeight = document.documentElement.scrollHeight - window.innerHeight
    const scrollPercent = Math.round((scrollTop / scrollHeight) * 100)

    if (scrollPercent > maxScroll) {
      maxScroll = scrollPercent
      milestones.forEach((milestone) => {
        if (scrollPercent >= milestone && !trackedMilestones.has(milestone)) {
          trackedMilestones.add(milestone)
          onScrollMilestone(milestone, scrollPercent)
        }
      })
    }
  }

  window.addEventListener('scroll', handleScroll, { passive: true })
  return () => window.removeEventListener('scroll', handleScroll)
}

/**
 * Setup use case card tracking
 */
export const setupUseCaseTracking = (
  onUseCaseView: (useCase: string) => void
): IntersectionObserver | null => {
  const useCaseCards = document.querySelectorAll('[data-clarity-use-case]')
  if (useCaseCards.length === 0) {
    return null
  }

  const observer = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          const card = entry.target as HTMLElement
          const useCase = card.getAttribute('data-clarity-use-case') || 'unknown'
          const title = card.querySelector('h3')?.textContent || useCase
          onUseCaseView(title)
          observer.unobserve(card)
        }
      })
    },
    { threshold: 0.5 }
  )

  useCaseCards.forEach((card) => {
    observer.observe(card)
  })

  return observer
}

/**
 * Setup navigation click tracking
 * Returns cleanup function
 */
export const setupNavigationTracking = (
  onNavigation: (destination: string) => void,
  onCTAClick: (location: string, type: string) => void
): (() => void) => {
  const clickHandlers: Array<{ element: Element; handler: (e: Event) => void }> = []

  // Track navigation clicks
  document.querySelectorAll('a[href^="#"]').forEach((anchor) => {
    const handler = function (e: Event) {
      e.preventDefault()
      const href = (this as HTMLAnchorElement).getAttribute('href')
      const destination = href?.replace('#', '') || 'unknown'

      // Track navigation
      if (destination !== 'waitlist') {
        onNavigation(destination)
      } else {
        onCTAClick('navigation_link', 'link')
      }

      // Special handling for "How It Works"
      if (href === '#how-it-works') {
        const target = document.querySelector('#how-it-works')
        if (target) {
          target.scrollIntoView({
            behavior: 'smooth',
            block: 'start',
          })
          return
        }
      }

      const target = document.querySelector(href || '')
      if (target) {
        target.scrollIntoView({
          behavior: 'smooth',
          block: 'start',
        })
      }
    }

    anchor.addEventListener('click', handler)
    clickHandlers.push({ element: anchor, handler })
  })

  // Track CTA button clicks
  document.querySelectorAll('a[href="#waitlist"]').forEach((button) => {
    const handler = () => {
      const dataLocation = button.getAttribute('data-clarity-location')
      const location =
        dataLocation ||
        (button.closest('header')
          ? 'header'
          : button.closest('section')?.id || 'unknown')
      const type = button.classList.contains('md-btn-filled') ? 'button' : 'link'
      onCTAClick(location, type)
    }

    button.addEventListener('click', handler)
    clickHandlers.push({ element: button, handler })
  })

  // Return cleanup function
  return () => {
    clickHandlers.forEach(({ element, handler }) => {
      element.removeEventListener('click', handler)
    })
  }
}

/**
 * Setup email input tracking
 * Returns cleanup function
 */
export const setupEmailInputTracking = (
  onEmailInteraction: (action: 'focus' | 'blur' | 'input') => void
): (() => void) => {
  const emailInput = document.getElementById('email')
  if (!emailInput) {
    return () => {}
  }

  const focusHandler = () => onEmailInteraction('focus')
  const blurHandler = () => onEmailInteraction('blur')
  const inputHandler = () => onEmailInteraction('input')

  emailInput.addEventListener('focus', focusHandler)
  emailInput.addEventListener('blur', blurHandler)
  emailInput.addEventListener('input', inputHandler)

  return () => {
    emailInput.removeEventListener('focus', focusHandler)
    emailInput.removeEventListener('blur', blurHandler)
    emailInput.removeEventListener('input', inputHandler)
  }
}

