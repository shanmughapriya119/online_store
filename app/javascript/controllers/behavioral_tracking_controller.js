// app/javascript/controllers/behavioral_tracking_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["quantity", "total"]

  connect() {
    this.setDeviceFingerprint()
    this.trackUserBehavior()
  }

  setDeviceFingerprint() {
    if (!localStorage.getItem('deviceFingerprint')) {
      const fingerprint = this.generateFingerprint()
      localStorage.setItem('deviceFingerprint', fingerprint)
    }
    
    // Store in session for server-side tracking
    this.sendToServer({
      device_fingerprint: localStorage.getItem('deviceFingerprint'),
      action: 'page_view',
      timestamp: new Date().toISOString()
    })
  }

  trackUserBehavior() {
    let mouseMovements = []
    let keyStrokes = []
    let scrollDepth = 0
    
    // Track mouse movements
    document.addEventListener('mousemove', (e) => {
      mouseMovements.push({
        x: e.clientX,
        y: e.clientY,
        timestamp: Date.now()
      })
    })
    
    // Track keyboard activity
    document.addEventListener('keydown', (e) => {
      keyStrokes.push({
        key: e.key,
        timestamp: Date.now()
      })
    })
    
    // Track scrolling
    document.addEventListener('scroll', () => {
      scrollDepth = Math.max(
        scrollDepth,
        (window.scrollY / (document.documentElement.scrollHeight - window.innerHeight)) * 100
      )
    })
    
    // Send behavioral data periodically
    setInterval(() => {
      this.sendToServer({
        mouse_movements: mouseMovements.splice(0, mouseMovements.length),
        key_strokes: keyStrokes.splice(0, keyStrokes.length),
        scroll_depth: scrollDepth,
        browsing_speed: this.calculateBrowsingSpeed()
      })
    }, 30000)
  }

  generateFingerprint() {
    const components = [
      navigator.userAgent,
      navigator.language,
      screen.colorDepth,
      new Date().getTimezoneOffset(),
      !!navigator.cookieEnabled,
      !!navigator.javaEnabled(),
      navigator.hardwareConcurrency || 'unknown'
    ].join('|')
    
    return btoa(components).substring(0, 32)
  }

  calculateBrowsingSpeed() {
    const now = Date.now()
    const lastInteraction = localStorage.getItem('lastInteraction') || now
    const timeDiff = (now - parseInt(lastInteraction)) / 1000
    localStorage.setItem('lastInteraction', now)
    
    return timeDiff
  }

  sendToServer(data) {
    fetch('/behavioral_data', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
      },
      body: JSON.stringify(data)
    }).catch(error => console.log('Behavioral tracking failed:', error))
  }

  // Cart quantity updates
  updateQuantity(event) {
    const input = event.target
    const form = input.closest('form')
    
    // Show loading state
    const submitBtn = form.querySelector('input[type="submit"]')
    const originalText = submitBtn.value
    submitBtn.value = 'Updating...'
    submitBtn.disabled = true
    
    // Submit form
    form.requestSubmit()
  }

  // MFA code auto-submit
  autoSubmitMFA(event) {
    const input = event.target
    if (input.value.length === 6) {
      input.form.requestSubmit()
    }
  }
}