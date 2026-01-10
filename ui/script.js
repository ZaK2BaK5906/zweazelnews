// Elements
const cameraOverlay = document.getElementById('cameraOverlay');
const articleEditor = document.getElementById('articleEditor');
const articleTitle = document.getElementById('articleTitle');
const articleContent = document.getElementById('articleContent');
const titleCount = document.getElementById('titleCount');
const contentCount = document.getElementById('contentCount');
const notificationsContainer = document.getElementById('notificationsContainer');
const progressContainer = document.getElementById('progressBarContainer');
const progressBar = document.getElementById('progressBar');

// Listen for NUI messages
window.addEventListener('message', function(event) {
    const data = event.data;

    switch(data.type) {
        case 'showCamera':
            if (data.enabled) {
                cameraOverlay.classList.remove('hidden');
            } else {
                cameraOverlay.classList.add('hidden');
            }
            break;

        case 'openArticleEditor':
            articleEditor.classList.remove('hidden');
            articleTitle.value = '';
            articleContent.value = '';
            updateCharCount();
            articleTitle.focus();
            break;

        case 'closeArticleEditor':
            articleEditor.classList.add('hidden');
            break;

        case 'showNotification':
            showNotification(data.title, data.message, data.notifType || 'info');
            break;

        case 'showProgress':
            showProgress(data.duration, data.label);
            break;

        case 'hideProgress':
            hideProgress();
            break;
    }
});

// Show custom notification
function showNotification(title, message, type) {
    const notif = document.createElement('div');
    notif.className = 'notification ' + type;
    
    let icon = '📰';
    if (type === 'success') icon = '✅';
    else if (type === 'error') icon = '❌';
    else if (type === 'info') icon = 'ℹ️';

    notif.innerHTML = '<div class="notification-icon">' + icon + '</div><div class="notification-content"><div class="notification-title">' + title + '</div><div class="notification-message">' + message + '</div></div>';

    notificationsContainer.appendChild(notif);

    setTimeout(function() {
        notif.style.animation = 'slideOutRight 0.3s ease-out';
        setTimeout(function() {
            notif.remove();
        }, 300);
    }, 5000);
}

// Show progress bar
function showProgress(duration, label) {
    progressContainer.classList.remove('hidden');
    progressBar.style.width = '0%';
    
    if (label) {
        document.querySelector('.progress-text').textContent = label;
    }

    const startTime = Date.now();
    const interval = setInterval(function() {
        const elapsed = Date.now() - startTime;
        const progress = Math.min((elapsed / duration) * 100, 100);
        progressBar.style.width = progress + '%';

        if (progress >= 100) {
            clearInterval(interval);
            setTimeout(hideProgress, 200);
        }
    }, 50);
}

// Hide progress bar
function hideProgress() {
    progressContainer.classList.add('hidden');
    progressBar.style.width = '0%';
}

articleTitle.addEventListener('input', updateCharCount);
articleContent.addEventListener('input', updateCharCount);

function updateCharCount() {
    titleCount.textContent = articleTitle.value.length + '/100';
    contentCount.textContent = articleContent.value.length + '/1000';
}

function publishArticle() {
    const title = articleTitle.value.trim();
    const content = articleContent.value.trim();

    if (!title || !content) return;
    if (title.length < 5 || content.length < 10) return;

    fetch('https://' + GetParentResourceName() + '/publishArticle', {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({title: title, content: content})
    }).then(function(response) { return response.json(); })
      .then(function(data) { if (data.success) closeEditor(); });
}

function closeEditor() {
    fetch('https://' + GetParentResourceName() + '/closeArticleEditor', {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({})
    });
    articleEditor.classList.add('hidden');
}

document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape' && !articleEditor.classList.contains('hidden')) {
        closeEditor();
    }
});

function GetParentResourceName() {
    let resourceName = 'zweazelnews';
    if (window.location.href.includes('://nui-internal/')) {
        resourceName = window.location.pathname.split('/')[1];
    } else if (window.location.href.includes('://nui-')) {
        const match = window.location.href.match(/nui-([^/]+)/);
        if (match) resourceName = match[1];
    }
    return resourceName;
}

// Breaking News
const breakingNews = document.getElementById('breakingNews');
const breakingTitle = document.getElementById('breakingTitle');
const breakingContent = document.getElementById('breakingContent');
const breakingAuthor = document.getElementById('breakingAuthor');

// Add to message listener
window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (data.type === 'showBreakingNews') {
        showBreakingNews(data.title, data.content, data.author);
    }
});

function showBreakingNews(title, content, author) {
    breakingTitle.textContent = title;
    breakingContent.textContent = content;
    breakingAuthor.textContent = author;
    
    breakingNews.classList.remove('hidden');
    
    // Auto close after 15 seconds
    setTimeout(function() {
        closeBreakingNews();
    }, 15000);
}

function closeBreakingNews() {
    breakingNews.classList.add('hidden');
}
