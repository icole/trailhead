import { Controller } from "@hotwired/stimulus"

// Task action functions
window.completeTask = function(taskId) {
  fetch(`/tasks/${taskId}/complete`, {
    method: 'PATCH',
    headers: {
      'Content-Type': 'application/json',
      'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
    }
  })
  .then(response => response.json())
  .then(data => {
    if (data.success) {
      showToast(data.message, 'success')
      removeTaskCard(taskId)
      updateCompletedMinutes(data.completed_minutes)
    } else {
      showToast(data.message, 'error')
    }
  })
  .catch(error => {
    showToast('Error completing task', 'error')
  })
}

window.skipTask = function(taskId) {
  fetch(`/tasks/${taskId}/skip`, {
    method: 'PATCH',
    headers: {
      'Content-Type': 'application/json',
      'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
    }
  })
  .then(response => response.json())
  .then(data => {
    if (data.success) {
      showToast(data.message, 'success')
      removeTaskCard(taskId)
    } else {
      showToast(data.message, 'error')
    }
  })
  .catch(error => {
    showToast('Error skipping task', 'error')
  })
}

window.nudgeTask = function(taskId) {
  fetch(`/tasks/${taskId}/nudge`, {
    method: 'PATCH',
    headers: {
      'Content-Type': 'application/json',
      'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
    }
  })
  .then(response => response.json())
  .then(data => {
    if (data.success) {
      showToast(data.message, 'success')
      removeTaskCard(taskId)
    } else {
      showToast(data.message, 'error')
    }
  })
  .catch(error => {
    showToast('Error nudging task', 'error')
  })
}

window.showNoteModal = function(taskId, currentNote) {
  const note = prompt('Add a note to this task:', currentNote)
  if (note !== null) {
    fetch(`/tasks/${taskId}/note`, {
      method: 'PATCH',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
      },
      body: JSON.stringify({ notes: note })
    })
    .then(response => response.json())
    .then(data => {
      if (data.success) {
        showToast(data.message, 'success')
        // Refresh page to show updated note
        location.reload()
      } else {
        showToast(data.message, 'error')
      }
    })
    .catch(error => {
      showToast('Error adding note', 'error')
    })
  }
}

function removeTaskCard(taskId) {
  const taskCard = document.querySelector(`[data-task-id="${taskId}"]`)
  if (taskCard) {
    taskCard.style.transition = 'opacity 0.3s ease'
    taskCard.style.opacity = '0'
    setTimeout(() => {
      taskCard.remove()
      checkEmptyState()
    }, 300)
  }
}

function updateCompletedMinutes(minutes) {
  const completedMinutesElement = document.querySelector('.completed-minutes')
  if (completedMinutesElement) {
    completedMinutesElement.textContent = minutes
  }
}

function checkEmptyState() {
  const taskCards = document.querySelectorAll('[data-task-id]')
  if (taskCards.length === 0) {
    location.reload() // Show empty state
  }
}

function showToast(message, type = 'success') {
  // Create toast element
  const toast = document.createElement('div')
  toast.className = `fixed top-4 right-4 px-4 py-2 rounded-md shadow-lg z-50 ${
    type === 'success' ? 'bg-green-500 text-white' : 'bg-red-500 text-white'
  }`
  toast.textContent = message
  
  document.body.appendChild(toast)
  
  // Remove toast after 3 seconds
  setTimeout(() => {
    toast.style.transition = 'opacity 0.3s ease'
    toast.style.opacity = '0'
    setTimeout(() => {
      if (document.body.contains(toast)) {
        document.body.removeChild(toast)
      }
    }, 300)
  }, 3000)
}