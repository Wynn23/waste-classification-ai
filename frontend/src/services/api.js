/**
 * API Service Client untuk Backend FastAPI WasteAI
 * Mendukung Autentikasi JWT (Login, Registrasi, Profile) & Klasifikasi Sampah
 */

// URL backend FastAPI (default port 8000)
const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000';

const TOKEN_KEY = 'wasteai_auth_token';
const USER_KEY = 'wasteai_auth_user';

// =========================================================================
// Helper Manajemen Token & LocalStorage
// =========================================================================

export function getAuthToken() {
  return localStorage.getItem(TOKEN_KEY);
}

export function setAuthToken(token) {
  if (token) {
    localStorage.setItem(TOKEN_KEY, token);
  } else {
    localStorage.removeItem(TOKEN_KEY);
  }
}

export function getStoredUser() {
  try {
    const raw = localStorage.getItem(USER_KEY);
    return raw ? JSON.parse(raw) : null;
  } catch (e) {
    return null;
  }
}

export function setStoredUser(user) {
  if (user) {
    localStorage.setItem(USER_KEY, JSON.stringify(user));
  } else {
    localStorage.removeItem(USER_KEY);
  }
}

export function clearAuthData() {
  localStorage.removeItem(TOKEN_KEY);
  localStorage.removeItem(USER_KEY);
}

function getAuthHeaders(isJson = true) {
  const headers = {};
  if (isJson) {
    headers['Content-Type'] = 'application/json';
    headers['Accept'] = 'application/json';
  }
  const token = getAuthToken();
  if (token) {
    headers['Authorization'] = `Bearer ${token}`;
  }
  return headers;
}


// =========================================================================
// API Autentikasi (Register, Login, Me, Logout)
// =========================================================================

/**
 * Mendaftarkan akun pengguna baru
 */
export async function registerUser({ username, email, password, full_name }) {
  try {
    const response = await fetch(`${API_BASE_URL}/auth/register`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: JSON.stringify({
        username: username.trim(),
        email: email.trim(),
        password,
        full_name: full_name ? full_name.trim() : null,
      }),
    });

    const data = await response.json();
    if (!response.ok) {
      throw new Error(data.detail || 'Gagal melakukan registrasi akun.');
    }

    // Simpan token dan info profil ke localStorage
    setAuthToken(data.access_token);
    setStoredUser(data.user);

    return data;
  } catch (error) {
    console.error('Error saat registrasi:', error);
    throw error;
  }
}

/**
 * Login pengguna dengan username/email dan kata sandi
 */
export async function loginUser({ username_or_email, password }) {
  try {
    const response = await fetch(`${API_BASE_URL}/auth/login`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: JSON.stringify({
        username_or_email: username_or_email.trim(),
        password,
      }),
    });

    const data = await response.json();
    if (!response.ok) {
      throw new Error(data.detail || 'Username/email atau kata sandi salah.');
    }

    // Simpan token dan user info
    setAuthToken(data.access_token);
    setStoredUser(data.user);

    return data;
  } catch (error) {
    console.error('Error saat login:', error);
    throw error;
  }
}

/**
 * Mengambil profil user yang sedang login dari backend
 */
export async function getProfile() {
  const token = getAuthToken();
  if (!token) return null;

  try {
    const response = await fetch(`${API_BASE_URL}/auth/me`, {
      method: 'GET',
      headers: getAuthHeaders(true),
    });

    if (response.status === 401) {
      clearAuthData();
      return null;
    }

    if (!response.ok) {
      throw new Error('Gagal mengambil data profil.');
    }

    const user = await response.json();
    setStoredUser(user);
    return user;
  } catch (error) {
    console.warn('Error saat verifikasi sesi profil:', error);
    return null;
  }
}

/**
 * Logout pengguna dan bersihkan sesi lokal
 */
export function logoutUser() {
  clearAuthData();
}


// =========================================================================
// API Klasifikasi Sampah & Riwayat
// =========================================================================

/**
 * Mengirim foto sampah untuk diklasifikasi (menyertakan token JWT jika login)
 * @param {File} imageFile 
 * @returns {Promise<Object>}
 */
export async function predictWaste(imageFile) {
  const formData = new FormData();
  formData.append('file', imageFile);

  const headers = {};
  const token = getAuthToken();
  if (token) {
    headers['Authorization'] = `Bearer ${token}`;
  }

  try {
    const response = await fetch(`${API_BASE_URL}/predict`, {
      method: 'POST',
      headers,
      body: formData,
    });

    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}));
      throw new Error(errorData.detail || `Server error: ${response.status}`);
    }

    return await response.json();
  } catch (error) {
    console.error('Error saat menghubungi endpoint /predict:', error);
    throw error;
  }
}

/**
 * Mengambil riwayat klasifikasi dari SQLite backend (difilter per user jika login)
 * @param {number} limit 
 * @returns {Promise<Object>}
 */
export async function getHistory(limit = 50) {
  try {
    const response = await fetch(`${API_BASE_URL}/history?limit=${limit}`, {
      method: 'GET',
      headers: getAuthHeaders(true),
    });
    if (!response.ok) {
      throw new Error(`Gagal mengambil riwayat: ${response.status}`);
    }
    return await response.json();
  } catch (error) {
    console.error('Error saat mengambil riwayat:', error);
    throw error;
  }
}

/**
 * Menghapus riwayat klasifikasi di SQLite
 * @returns {Promise<Object>}
 */
export async function clearHistory() {
  try {
    const response = await fetch(`${API_BASE_URL}/history`, {
      method: 'DELETE',
      headers: getAuthHeaders(true),
    });
    if (!response.ok) {
      throw new Error(`Gagal menghapus riwayat: ${response.status}`);
    }
    return await response.json();
  } catch (error) {
    console.error('Error saat menghapus riwayat:', error);
    throw error;
  }
}

/**
 * Mengambil daftar kelas sampah dan panduannya
 * @returns {Promise<Array>}
 */
export async function getClasses() {
  try {
    const response = await fetch(`${API_BASE_URL}/classes`, {
      headers: { 'Accept': 'application/json' },
    });
    if (!response.ok) {
      throw new Error(`Gagal mengambil data kelas: ${response.status}`);
    }
    return await response.json();
  } catch (error) {
    console.error('Error saat mengambil daftar kelas:', error);
    throw error;
  }
}

/**
 * Memeriksa status kesehatan backend FastAPI
 * @returns {Promise<Object>}
 */
export async function checkBackendHealth() {
  try {
    const response = await fetch(`${API_BASE_URL}/`, {
      method: 'GET',
      headers: { 'Accept': 'application/json' },
      signal: AbortSignal.timeout(3000)
    });
    if (!response.ok) return { online: false };
    const data = await response.json();
    return { online: true, ...data };
  } catch (error) {
    return { online: false, error: error.message };
  }
}

// =========================================================================
// API Rewards (backend permanen — sinkron saat login, fallback guest localStorage)
// =========================================================================

export async function getRewardsMe() {
  const res = await fetch(`${API_BASE_URL}/rewards/me`, {
    method: 'GET',
    headers: getAuthHeaders(true),
  });
  if (!res.ok) {
    const err = await res.json().catch(() => ({}));
    throw new Error(err.detail || `Gagal memuat rewards: ${res.status}`);
  }
  return await res.json();
}

export async function claimDailyRewardApi() {
  const res = await fetch(`${API_BASE_URL}/rewards/daily-claim`, {
    method: 'POST',
    headers: getAuthHeaders(true),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.detail || 'Gagal klaim bonus harian.');
  return data;
}

export async function redeemRewardApi(rewardId) {
  const res = await fetch(`${API_BASE_URL}/rewards/redeem`, {
    method: 'POST',
    headers: getAuthHeaders(true),
    body: JSON.stringify({ reward_id: rewardId }),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.detail || 'Gagal menukar hadiah.');
  return data;
}

export async function getRewardsCatalogApi() {
  const res = await fetch(`${API_BASE_URL}/rewards/catalog`, {
    headers: { 'Accept': 'application/json' },
  });
  if (!res.ok) throw new Error(`Gagal memuat katalog: ${res.status}`);
  return await res.json();
}

export async function getLeaderboardApi(limit = 10) {
  const res = await fetch(`${API_BASE_URL}/rewards/leaderboard?limit=${limit}`, {
    headers: { 'Accept': 'application/json' },
  });
  if (!res.ok) throw new Error(`Gagal memuat leaderboard: ${res.status}`);
  return await res.json();
}
