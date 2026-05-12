// FRONTEND API CONFIGURATION UPDATE
// Update js/app.js with these changes

/* ============================
   REQUIRED CHANGES IN app.js
   ============================ */

// 1. CHANGE LINE 9 (API base URL):
// OLD:
// const API = 'api';

// NEW:
// const API = 'http://localhost:3000/api';

// 2. UPDATE checkAuth() function (around line 65):
async function checkAuth() {
  try {
    const token = localStorage.getItem('token');
    if (!token) {
      return;
    }

    const res = await fetch(`${API}/auth/check`, {
      headers: {
        'Authorization': `Bearer ${token}`,
        'Content-Type': 'application/json'
      }
    });
    const data = await res.json();

    if (data.success) {
      currentUser = data.user;
      updateAuthUI();
    } else {
      // Token invalid, clear it
      localStorage.removeItem('token');
    }
  } catch (err) {
    console.error('Auth check failed:', err);
    localStorage.removeItem('token');
  }
}

// 3. UPDATE handleLogout() function (around line 100):
async function handleLogout() {
  try {
    const token = localStorage.getItem('token');
    if (token) {
      await fetch(`${API}/auth/logout`, {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${token}`,
          'Content-Type': 'application/json'
        }
      });
    }
  } catch (err) {}

  // Clear token from localStorage
  localStorage.removeItem('token');
  currentUser = null;
  updateAuthUI();
  closeUserMenu();
  render();
  showToast('Signed out successfully');
}

// 4. UPDATE loadResources() function (around line 155):
async function loadResources() {
  const params = new URLSearchParams();
  if (activeTab !== 'all') params.set('subject', activeTab);
  if (activeFilter !== 'all') params.set('category', activeFilter);
  if (searchQuery) params.set('search', searchQuery);

  try {
    const url = `${API}/resources?${params.toString()}`;
    const token = localStorage.getItem('token');
    
    const headers = { 'Content-Type': 'application/json' };
    if (token) {
      headers['Authorization'] = `Bearer ${token}`;
    }

    const res = await fetch(url, { headers });
    const data = await res.json();

    if (data.success) {
      resources = data.data;
      render();
    }
  } catch (err) {
    console.error('Failed to load resources:', err);
    showToast('Failed to load resources');
  }
}

// 5. UPDATE loadStats() function (around line 185):
async function loadStats() {
  try {
    const res = await fetch(`${API}/resources/stats`);
    const data = await res.json();

    if (data.success) {
      document.getElementById('totalCount').textContent = data.data.total_resources || 0;
    }
  } catch (err) {
    console.error('Failed to load stats:', err);
  }
}

// 6. UPDATE toggleFavorite() function (around line 310):
async function toggleFavorite(id, e) {
  if (!currentUser) {
    showToast('Please sign in to save favorites');
    return;
  }
  if (e) e.stopPropagation();

  try {
    const token = localStorage.getItem('token');
    
    // Check if already favorite
    const resource = resources.find(r => r.id === id);
    const isFavorite = resource?.is_favorite;
    
    const method = isFavorite ? 'DELETE' : 'POST';
    const endpoint = isFavorite ? `/api/resources/${id}/favorite` : `/api/resources/${id}/favorite`;
    
    const res = await fetch(`${API}${endpoint.replace('/api', '')}`, {
      method,
      headers: {
        'Authorization': `Bearer ${token}`,
        'Content-Type': 'application/json'
      }
    });

    const data = await res.json();

    if (data.success) {
      showToast(data.message);
      loadResources();
    } else {
      showToast('Failed to update favorite');
    }
  } catch (err) {
    console.error('Favorite error:', err);
    showToast('Failed to update favorites');
  }
}

// 7. UPDATE showFavorites() function (around line 330):
async function showFavorites(e) {
  if (e) e.preventDefault();
  
  if (!currentUser) {
    showToast('Please sign in to view favorites');
    return;
  }

  document.getElementById('mobileMenu').classList.remove('open');

  try {
    const token = localStorage.getItem('token');
    
    const res = await fetch(`${API}/resources/user/favorites`, {
      headers: {
        'Authorization': `Bearer ${token}`,
        'Content-Type': 'application/json'
      }
    });
    const data = await res.json();

    if (data.success) {
      resources = data.data;
      activeTab = 'all';
      activeFilter = 'all';
      searchQuery = '';
      document.getElementById('searchInput').value = '';
      document.getElementById('clearBtn').style.display = 'none';

      const sTag = document.getElementById('sectionTag');
      sTag.textContent = 'MY FAVORITES';
      sTag.className = 'section-tag tag-all';

      document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
      document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
      render();

      document.querySelector('.main').scrollIntoView({ behavior: 'smooth' });
    } else {
      showToast('Failed to load favorites');
    }
  } catch (err) {
    console.error('Favorites error:', err);
    showToast('Failed to load favorites');
  }
}

// 8. UPDATE Login/Register Modal Functions:
// In your openLoginModal() or handleLogin() function, add:
async function handleLogin(email, password) {
  try {
    const res = await fetch(`${API}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ identifier: email, password })
    });

    const data = await res.json();
    
    if (data.success) {
      // Store JWT token
      localStorage.setItem('token', data.token);
      currentUser = data.user;
      updateAuthUI();
      closeLoginModal();
      showToast('Login successful!');
      loadResources();
    } else {
      showToast(data.message || 'Login failed');
    }
  } catch (error) {
    console.error('Login error:', error);
    showToast('Login failed: ' + error.message);
  }
}

async function handleRegister(username, email, password) {
  try {
    const res = await fetch(`${API}/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ username, email, password })
    });

    const data = await res.json();
    
    if (data.success) {
      // Store JWT token
      localStorage.setItem('token', data.token);
      currentUser = data.user;
      updateAuthUI();
      closeLoginModal();
      showToast('Registration successful!');
      loadResources();
    } else {
      showToast(data.message || 'Registration failed');
    }
  } catch (error) {
    console.error('Registration error:', error);
    showToast('Registration failed: ' + error.message);
  }
}

// 9. UPDATE saveProfile() function:
async function saveProfile() {
  const username = document.getElementById('profileUsername').value.trim();
  const bio = document.getElementById('profileBio')?.value.trim() || '';
  const oldPassword = document.getElementById('profileOldPassword')?.value;
  const newPassword = document.getElementById('profilePassword')?.value;
  const confirmPassword = document.getElementById('profileConfirmPassword')?.value;

  try {
    const token = localStorage.getItem('token');

    // Update profile
    if (username || bio) {
      const res = await fetch(`${API}/auth/profile`, {
        method: 'PUT',
        headers: {
          'Authorization': `Bearer ${token}`,
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({ username, bio })
      });

      const data = await res.json();
      if (!data.success) {
        showToast(data.message);
        return;
      }
    }

    // Change password if provided
    if (oldPassword && newPassword && confirmPassword) {
      const res = await fetch(`${API}/auth/change-password`, {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${token}`,
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({
          oldPassword,
          newPassword,
          confirmPassword
        })
      });

      const data = await res.json();
      if (!data.success) {
        showToast(data.message);
        return;
      }
    }

    showToast('Profile updated!');
    closeProfileModal();
    checkAuth();
  } catch (err) {
    console.error('Profile update error:', err);
    showToast('Update failed');
  }
}

// 10. UPDATE openUploadModal() - when uploading resources:
async function handleUpload(formData) {
  try {
    if (!currentUser) {
      showToast('Please sign in to upload');
      return;
    }

    const token = localStorage.getItem('token');

    const res = await fetch(`${API}/resources`, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${token}`
        // Don't set Content-Type for FormData, let browser set it
      },
      body: formData
    });

    const data = await res.json();

    if (data.success) {
      showToast('Resource uploaded successfully!');
      closeUploadModal();
      loadResources();
    } else {
      showToast(data.message || 'Upload failed');
    }
  } catch (error) {
    console.error('Upload error:', error);
    showToast('Upload failed: ' + error.message);
  }
}

// ============================
// IMPORTANT NOTES
// ============================
/* 
1. Replace all API calls from the old PHP endpoints to new Node.js endpoints
2. Always include JWT token in Authorization header for protected routes
3. Store token in localStorage after successful login/registration
4. Clear token from localStorage on logout
5. Update API_BASE_URL to http://localhost:3000/api for development
6. For production, update to your deployed server URL
7. All API responses follow the same format:
   {
     success: boolean,
     message?: string,
     data?: any,
     token?: string (for login/register),
     pagination?: { currentPage, perPage, total, totalPages }
   }
*/
