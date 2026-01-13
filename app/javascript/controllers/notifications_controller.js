import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

// This controller handles real-time notification updates for the navbar
export default class extends Controller {
  static targets = ["requestsBadge", "messagesBadge", "mobileRequestsBadge", "mobileMessagesBadge"]
  static values = { userId: Number }

  connect() {
    if (!this.userIdValue) return
    
    this.subscription = createConsumer().subscriptions.create(
      { channel: "NotificationsChannel" },
      {
        received: (data) => this.handleNotification(data)
      }
    )
  }

  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
  }

  handleNotification(data) {
    if (data.type === "requests_count") {
      this.updateRequestsBadge(data.count)
    } else if (data.type === "messages_count") {
      this.updateMessagesBadge(data.count)
    } else if (data.type === "all_counts") {
      this.updateRequestsBadge(data.requests_count)
      this.updateMessagesBadge(data.messages_count)
    }
  }

  updateRequestsBadge(count) {
    const displayCount = count > 99 ? '99+' : count.toString()
    
    // Update desktop badge
    if (this.hasRequestsBadgeTarget) {
      if (count > 0) {
        this.requestsBadgeTarget.textContent = displayCount
        this.requestsBadgeTarget.classList.remove('hidden')
      } else {
        this.requestsBadgeTarget.classList.add('hidden')
      }
    }
    
    // Update mobile badge
    if (this.hasMobileRequestsBadgeTarget) {
      if (count > 0) {
        this.mobileRequestsBadgeTarget.textContent = displayCount
        this.mobileRequestsBadgeTarget.classList.remove('hidden')
      } else {
        this.mobileRequestsBadgeTarget.classList.add('hidden')
      }
    }
  }

  updateMessagesBadge(count) {
    const displayCount = count > 99 ? '99+' : count.toString()
    
    // Update desktop badge
    if (this.hasMessagesBadgeTarget) {
      if (count > 0) {
        this.messagesBadgeTarget.textContent = displayCount
        this.messagesBadgeTarget.classList.remove('hidden')
      } else {
        this.messagesBadgeTarget.classList.add('hidden')
      }
    }
    
    // Update mobile badge
    if (this.hasMobileMessagesBadgeTarget) {
      if (count > 0) {
        this.mobileMessagesBadgeTarget.textContent = displayCount
        this.mobileMessagesBadgeTarget.classList.remove('hidden')
      } else {
        this.mobileMessagesBadgeTarget.classList.add('hidden')
      }
    }
  }
}

