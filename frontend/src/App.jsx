import React, { useState, useEffect, useRef } from 'react';
import Navbar from './components/Navbar';
import ImageUploader from './components/ImageUploader';
import PredictionResult from './components/PredictionResult';
import PredictionHistory from './components/PredictionHistory';
import ClassGuide from './components/ClassGuide';
import AuthModal from './components/AuthModal';
import Rewards from './components/Rewards';
import { 
  predictWaste, 
  getHistory, 
  clearHistory, 
  checkBackendHealth,
  getStoredUser,
  getProfile,
  logoutUser,
  getRewardsMe,
} from './services/api';
import { getRewardsState, handleClassificationReward, mapBackendToState, getLevelInfo } from './services/rewards';

export default function App() {
  const [activeTab, setActiveTab] = useState('scanner');
  const [predictionResult, setPredictionResult] = useState(null);
  const [isLoading, setIsLoading] = useState(false);
  const [errorMessage, setErrorMessage] = useState(null);
  const [successToast, setSuccessToast] = useState(null);
  const [historyData, setHistoryData] = useState({ total: 0, items: [] });
  const [isHistoryLoading, setIsHistoryLoading] = useState(false);
  const [backendStatus, setBackendStatus] = useState({ online: false });
  
  // User Authentication States
  const [currentUser, setCurrentUser] = useState(() => getStoredUser());
  const [isAuthModalOpen, setIsAuthModalOpen] = useState(false);
  const [rewardsState, setRewardsState] = useState(() => getRewardsState(getStoredUser()));
  const [rewardsToast, setRewardsToast] = useState(null);

  const resultRef = useRef(null);

  const refreshRewards = async () => {
    if (currentUser) {
      try {
        const data = await getRewardsMe();
        const mapped = mapBackendToState(data);
        if (mapped) setRewardsState(mapped);
        else setRewardsState(getRewardsState(currentUser));
      } catch {
        setRewardsState(getRewardsState(currentUser));
      }
    } else {
      setRewardsState(getRewardsState(currentUser));
    }
  };

  // Periksa koneksi backend, ambil profil terbaru, dan muat riwayat
  useEffect(() => {
    checkHealth();
    verifyAuthSession();
    fetchHistory();
  }, []);

  // Sinkronkan rewards saat user berganti (login/logout) — backend jika login
  useEffect(() => {
    refreshRewards();
  }, [currentUser]);

  const checkHealth = async () => {
    const status = await checkBackendHealth();
    setBackendStatus(status);
  };

  const verifyAuthSession = async () => {
    const profile = await getProfile();
    if (profile) {
      setCurrentUser(profile);
    } else if (currentUser) {
      setCurrentUser(null);
    }
  };

  const fetchHistory = async () => {
    setIsHistoryLoading(true);
    try {
      const data = await getHistory(50);
      setHistoryData(data);
    } catch (err) {
      console.warn('Gagal memuat riwayat:', err);
    } finally {
      setIsHistoryLoading(false);
    }
  };

  const handleClassify = async (file) => {
    setIsLoading(true);
    setErrorMessage(null);

    try {
      const result = await predictWaste(file);
      setPredictionResult(result);

      // Rewards: backend permanen jika login, fallback localStorage jika tamu (hindari double)
      try {
        if (currentUser && result.reward_points_earned != null) {
          // Backend sudah beri poin (+streak). Refresh dari server & notif level-up
          const prevPoints = rewardsState?.points ?? 0;
          const prevLvl = getLevelInfo(prevPoints).level;
          const newTotal = result.reward_total_points ?? prevPoints + result.reward_points_earned;
          const newLvl = getLevelInfo(newTotal).level;
          if (newLvl > prevLvl) {
            showToast(`+${result.reward_points_earned} poin! Naik ke ${getLevelInfo(newTotal).title} Lv.${newLvl} 🎉`);
          } else {
            setRewardsToast(`+${result.reward_points_earned} poin untuk ${result.predicted_class}!`);
            setTimeout(() => setRewardsToast(null), 4000);
          }
          refreshRewards();
        } else if (!currentUser) {
          const rewardRes = handleClassificationReward(currentUser, result);
          setRewardsState(rewardRes.state);
          if (rewardRes.leveledUp) {
            showToast(`+${rewardRes.amount} poin! Naik ke ${rewardRes.newLevelInfo.title} Lv.${rewardRes.newLevelInfo.level} 🎉`);
          } else {
            setRewardsToast(`+${rewardRes.amount} poin untuk ${result.predicted_class}!`);
            setTimeout(() => setRewardsToast(null), 4000);
          }
        } else {
          // Login tapi backend belum return poin (mis. error) -> refresh
          refreshRewards();
        }
      } catch (e) {
        console.warn('Rewards error:', e);
      }
      
      // Refresh riwayat setelah klasifikasi baru berhasil
      fetchHistory();

      // Scroll ke hasil
      setTimeout(() => {
        resultRef.current?.scrollIntoView({ behavior: 'smooth' });
      }, 100);
    } catch (err) {
      console.error('Klasifikasi gagal:', err);
      setErrorMessage(
        err.message.includes('Failed to fetch')
          ? 'Tidak dapat terhubung ke Backend FastAPI di port 8000. Pastikan server backend sudah aktif.'
          : err.message
      );
    } finally {
      setIsLoading(false);
    }
  };

  const handleClearHistory = async () => {
    const confirmText = currentUser 
      ? `Apakah Anda yakin ingin menghapus seluruh riwayat klasifikasi akun @${currentUser.username}?`
      : 'Apakah Anda yakin ingin menghapus seluruh riwayat klasifikasi?';
      
    if (!window.confirm(confirmText)) {
      return;
    }
    try {
      await clearHistory();
      fetchHistory();
      showToast('Riwayat klasifikasi berhasil dihapus.');
    } catch (err) {
      alert('Gagal menghapus riwayat: ' + err.message);
    }
  };

  const handleAuthSuccess = (user, message) => {
    setCurrentUser(user);
    showToast(message || `Selamat datang, ${user.full_name || user.username}!`);
    fetchHistory(); // Ambil riwayat khusus user yang login
  };

  const handleLogout = () => {
    logoutUser();
    setCurrentUser(null);
    showToast('Anda telah keluar akun.');
    fetchHistory(); // Muat ulang riwayat publik
  };

  const showToast = (message) => {
    setSuccessToast(message);
    setTimeout(() => {
      setSuccessToast(null);
    }, 4000);
  };

  return (
    <div className="min-h-screen flex flex-col justify-between selection:bg-eco-500 selection:text-black">
      {/* Navbar Header */}
      <Navbar
        onNavClick={(tab) => setActiveTab(tab)}
        activeTab={activeTab}
        currentUser={currentUser}
        onOpenAuth={() => setIsAuthModalOpen(true)}
        onLogout={handleLogout}
        rewardsState={rewardsState}
      />

      {/* Main Container */}
      <main className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 py-8 sm:py-12 w-full flex-grow space-y-8">
        {/* Success Toast Banner */}
        {successToast && (
          <div className="p-3.5 rounded-xl bg-emerald-950/80 border border-emerald-600/50 text-emerald-200 text-sm flex items-center justify-between shadow-lg animate-fadeIn">
            <div className="flex items-center space-x-2.5">
              <span className="text-lg">✅</span>
              <span>{successToast}</span>
            </div>
            <button
              onClick={() => setSuccessToast(null)}
              className="text-emerald-400 hover:text-white text-xs px-2 py-0.5 rounded bg-emerald-900/40"
            >
              ✕
            </button>
          </div>
        )}

        {/* Rewards Earned Toast */}
        {rewardsToast && (
          <div className="p-3.5 rounded-xl bg-gradient-to-r from-amber-600 to-orange-500 text-white text-sm flex items-center justify-between shadow-lg border border-amber-400/40 animate-fadeIn">
            <div className="flex items-center space-x-2.5">
              <span className="text-lg">⭐</span>
              <span className="font-semibold">{rewardsToast}</span>
              <button
                onClick={() => setActiveTab('rewards')}
                className="ml-2 px-2.5 py-1 rounded-full bg-white/20 hover:bg-white/30 text-xs font-bold border border-white/30"
              >
                Lihat Rewards →
              </button>
            </div>
            <button
              onClick={() => setRewardsToast(null)}
              className="text-white/80 hover:text-white text-xs px-2 py-0.5 rounded bg-black/20"
            >
              ✕
            </button>
          </div>
        )}

        {/* Error Notification Banner */}
        {errorMessage && (
          <div className="p-4 rounded-xl bg-red-950/80 border border-red-800/80 text-red-200 text-sm flex items-start justify-between shadow-lg">
            <div className="flex items-start space-x-3">
              <span className="text-xl">⚠️</span>
              <div>
                <strong className="block font-semibold">Gagal Memproses:</strong>
                <span>{errorMessage}</span>
              </div>
            </div>
            <button
              onClick={() => setErrorMessage(null)}
              className="text-red-400 hover:text-white text-xs px-2 py-1 rounded bg-red-900/40"
            >
              Tutup
            </button>
          </div>
        )}

        {/* Tab 1: Scanner & Klasifikasi */}
        {activeTab === 'scanner' && (
          <div className="space-y-8">
            <ImageUploader
              onClassify={handleClassify}
              isLoading={isLoading}
            />

            {/* Prediction Result Section */}
            {predictionResult && (
              <div ref={resultRef}>
                <PredictionResult result={predictionResult} />
              </div>
            )}
          </div>
        )}

        {/* Tab 2: Riwayat Klasifikasi */}
        {activeTab === 'history' && (
          <PredictionHistory
            history={historyData}
            onClearHistory={handleClearHistory}
            onRefresh={fetchHistory}
            isLoading={isHistoryLoading}
            currentUser={currentUser}
            onOpenAuth={() => setIsAuthModalOpen(true)}
          />
        )}

        {/* Tab 3: Panduan 6 Kelas Sampah */}
        {activeTab === 'classes' && (
          <ClassGuide />
        )}

        {/* Tab 4: Rewards */}
        {activeTab === 'rewards' && (
          <Rewards
            currentUser={currentUser}
            rewardsState={rewardsState}
            onRefresh={refreshRewards}
            showToast={showToast}
          />
        )}
      </main>

      {/* Auth Modal (Login & Register) */}
      <AuthModal
        isOpen={isAuthModalOpen}
        onClose={() => setIsAuthModalOpen(false)}
        onAuthSuccess={handleAuthSuccess}
      />

      {/* Footer */}
      <footer className="border-t border-forest-border bg-forest-dark/95 py-6 mt-12 text-center text-xs text-slate-500">
        <div className="max-w-5xl mx-auto px-4 flex flex-col sm:flex-row items-center justify-between gap-3">
          <div>
            WasteAI &bull; FastAPI (Python) &bull; React + Vite &bull; Tailwind CSS &bull; TensorFlow &bull; SQLite
          </div>
          <div>
            Proyek Tugas Besar Klasifikasi Sampah Cerdas &copy; 2026
          </div>
        </div>
      </footer>
    </div>
  );
}
