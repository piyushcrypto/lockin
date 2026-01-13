import { Controller } from "@hotwired/stimulus"

// This controller styles chat messages based on the current user
// Since ActionCable broadcasts don't have access to current_user (Devise),
// we style messages on the client side using data attributes.
export default class extends Controller {
  static values = { currentUser: Number }
  static targets = ["container"]

  connect() {
    this.styleAllMessages()
    this.observeNewMessages()
  }

  disconnect() {
    if (this.observer) {
      this.observer.disconnect()
    }
  }

  styleAllMessages() {
    const messages = this.containerTarget.querySelectorAll('.message-bubble')
    messages.forEach(message => this.styleMessage(message))
  }

  observeNewMessages() {
    // Watch for new messages being added via Turbo Streams
    this.observer = new MutationObserver((mutations) => {
      mutations.forEach((mutation) => {
        mutation.addedNodes.forEach((node) => {
          if (node.nodeType === Node.ELEMENT_NODE) {
            if (node.classList?.contains('message-bubble')) {
              this.styleMessage(node)
            }
            // Also check for nested message bubbles
            const nestedMessages = node.querySelectorAll?.('.message-bubble')
            if (nestedMessages) {
              nestedMessages.forEach(msg => this.styleMessage(msg))
            }
          }
        })
      })
    })

    this.observer.observe(this.containerTarget, {
      childList: true,
      subtree: true
    })
  }

  styleMessage(messageEl) {
    const senderId = parseInt(messageEl.dataset.senderId)
    const isOwnMessage = senderId === this.currentUserValue

    // Get child elements
    const contentWrapper = messageEl.querySelector('.message-content')
    const avatar = messageEl.querySelector('.message-avatar')
    const messageBox = messageEl.querySelector('.message-box')
    const senderName = messageEl.querySelector('.message-sender-name')
    const messageTime = messageEl.querySelector('.message-time')

    if (isOwnMessage) {
      // Own message styling
      messageEl.classList.remove('justify-start')
      messageEl.classList.add('justify-end')
      
      if (contentWrapper) {
        contentWrapper.classList.add('flex-row-reverse')
      }
      
      // Hide avatar for own messages
      if (avatar) {
        avatar.classList.add('hidden')
      }
      
      // Style message box
      if (messageBox) {
        messageBox.classList.remove('bg-gray-100', 'text-gray-900', 'rounded-bl-sm')
        messageBox.classList.add('bg-[#22c55e]', 'text-white', 'rounded-br-sm')
      }
      
      // Hide sender name for own messages
      if (senderName) {
        senderName.classList.add('hidden')
      }
      
      // Update time color
      if (messageTime) {
        messageTime.classList.remove('text-gray-400')
        messageTime.classList.add('text-white/60')
      }
    } else {
      // Other's message styling (default, but ensure correct classes)
      messageEl.classList.remove('justify-end')
      messageEl.classList.add('justify-start')
      
      if (contentWrapper) {
        contentWrapper.classList.remove('flex-row-reverse')
      }
      
      // Show avatar
      if (avatar) {
        avatar.classList.remove('hidden')
      }
      
      // Style message box
      if (messageBox) {
        messageBox.classList.remove('bg-[#22c55e]', 'text-white', 'rounded-br-sm')
        messageBox.classList.add('bg-gray-100', 'text-gray-900', 'rounded-bl-sm')
      }
      
      // Show sender name
      if (senderName) {
        senderName.classList.remove('hidden')
      }
      
      // Update time color
      if (messageTime) {
        messageTime.classList.remove('text-white/60')
        messageTime.classList.add('text-gray-400')
      }
    }
  }
}

