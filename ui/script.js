// Elements
const cameraOverlay = document.getElementById('cameraOverlay');
const articleEditor = document.getElementById('articleEditor');
const articleTitle = document.getElementById('articleTitle');
const articleContent = document.getElementById('articleContent');
const titleCount = document.getElementById('titleCount');
const contentCount = document.getElementById('contentCount');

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
    }
});

// Character count updates
articleTitle.addEventListener('input', updateCharCount);
articleContent.addEventListener('input', updateCharCount);

function updateCharCount() {
    titleCount.textContent = `${articleTitle.value.length}/100`;
    contentCount.textContent = `${articleContent.value.length}/1000`;
}

// Publish article
function publishArticle() {
    const title = articleTitle.value.trim();
    const content = articleContent.value.trim();

    if (!title || !content) {
        return;
    }

    if (title.length < 5 || content.length < 10) {
        return;
    }

    // Send to Lua
    fetch(`https://${GetParentResourceName()}/publishArticle`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            title: title,
            content: content
        })
    }).then(response => response.json())
      .then(data => {
        if (data.success) {
            closeEditor();
        }
      });
}

// Close editor
function closeEditor() {
    fetch(`https://${GetParentResourceName()}/closeArticleEditor`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({})
    });

    articleEditor.classList.add('hidden');
}

// ESC key to close editor
document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        if (!articleEditor.classList.contains('hidden')) {
            closeEditor();
        }
    }
});

// Get resource name helper
function GetParentResourceName() {
    let resourceName = 'zweazelnews';
    if (window.location.href.includes('://nui-internal/')) {
        resourceName = window.location.pathname.split('/')[1];
    } else if (window.location.href.includes('://nui-')) {
        const match = window.location.href.match(/nui-([^/]+)/);
        if (match) {
            resourceName = match[1];
        }
    }
    return resourceName;
}

// Debug mode
const DEBUG = false;
if (DEBUG) {
    window.addEventListener('load', function() {
        // Test camera overlay
        setTimeout(() => {
            cameraOverlay.classList.remove('hidden');
        }, 1000);

        // Test article editor
        setTimeout(() => {
            articleEditor.classList.remove('hidden');
        }, 3000);
    });
}
