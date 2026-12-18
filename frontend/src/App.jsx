import React, { useState, useEffect, useRef } from 'react';
import Navbar from './components/Navbar';
import LandingPage from './components/LandingPage';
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
  const [activeTab, setActiveTab] = useState('landing');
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

  useEffect(() => {
    checkHealth();
    verifyAuthSession();
    fetchHistory();
  }, []);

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

      try {
        if (currentUser && result.reward_points_earned != null) {
          const prevPoints = rewardsState?.points ?? 0;
          const prevLvl = getLevelInfo(prevPoints).level;
          const newTotal = result.reward_total_points ?? prevPoints + result.reward_points_earned;
          const newLvl = getLevelInfo(newTotal).level;
          if (newLvl > prevLvl) {
            showToast(`+${result.reward_points_earned} poin. Naik ke ${getLevelInfo(newTotal).title} Lv.${newLvl}.`);
          } else {
            setRewardsToast(`+${result.reward_points_earned} poin untuk ${result.predicted_class}.`);
            setTimeout(() => setRewardsToast(null), 4000);
          }
          refreshRewards();
        } else if (!currentUser) {
          const rewardRes = handleClassificationReward(currentUser, result);
          setRewardsState(rewardRes.state);
          if (rewardRes.leveledUp) {
            showToast(`+${rewardRes.amount} poin. Naik ke ${rewardRes.newLevelInfo.title} Lv.${rewardRes.newLevelInfo.level}.`);
          } else {
            setRewardsToast(`+${rewardRes.amount} poin untuk ${result.predicted_class}.`);
            setTimeout(() => setRewardsToast(null), 4000);
          }
        } else {
          refreshRewards();
        }
      } catch (e) {
        console.warn('Rewards error:', e);
      }

      fetchHistory();

      setTimeout(() => {
        resultRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' });
      }, 100);
    } catch (err) {
      console.error('Klasifikasi gagal:', err);
      setErrorMessage(
        err.message.includes('Failed to fetch')
          ? 'Tidak dapat terhubung ke backend FastAPI di port 8000. Pastikan server backend sudah aktif.'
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
    showToast(message || `Selamat datang, ${user.full_name || user.username}.`);
    fetchHistory();
  };

  const handleLogout = () => {
    logoutUser();
    setCurrentUser(null);
    showToast('Anda telah keluar akun.');
    fetchHistory();
  };

  const showToast = (message) => {
    setSuccessToast(message);
    setTimeout(() => {
      setSuccessToast(null);
    }, 4000);
  };

  return (
    <div className="flex min-h-screen flex-col bg-concrete text-ink">
      <Navbar
        onNavClick={(tab) => setActiveTab(tab)}
        activeTab={activeTab}
        currentUser={currentUser}
        onOpenAuth={() => setIsAuthModalOpen(true)}
        onLogout={handleLogout}
        rewardsState={rewardsState}
      />

      <main className="mx-auto w-full max-w-6xl flex-grow space-y-6 px-4 py-6 sm:px-6 sm:py-10 lg:px-8">
        {/* Notifikasi */}
        <div className="space-y-2.5">
          {successToast && (
            <div className="flex items-center justify-between gap-3 border-2 border-ink bg-panel p-3 animate-fadeIn">
              <div className="flex items-center gap-2.5">
                <span className="h-5 w-1.5 shrink-0 bg-organic" aria-hidden="true" />
                <span className="text-small font-semibold">{successToast}</span>
              </div>
              <button
                type="button"
                onClick={() => setSuccessToast(null)}
                className="shrink-0 border-2 border-ink/15 px-2 py-0.5 text-micro font-bold text-ink-soft transition-colors hover:border-ink hover:text-ink"
              >
                Tutup
              </button>
            </div>
          )}

          {rewardsToast && (
            <div className="flex flex-wrap items-center justify-between gap-3 border-2 border-ink bg-signal p-3 animate-fadeIn">
              <span className="text-small font-extrabold">{rewardsToast}</span>
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => setActiveTab('rewards')}
                  className="border-2 border-ink bg-ink px-2.5 py-1 text-micro font-bold text-panel transition-colors hover:bg-ink-soft focus-on-dark"
                >
                  Lihat poin
                </button>
                <button
                  type="button"
                  onClick={() => setRewardsToast(null)}
                  className="px-1.5 py-1 text-micro font-bold text-ink/70 hover:text-ink"
                  aria-label="Tutup notifikasi poin"
                >
                  Tutup
                </button>
              </div>
            </div>
          )}

          {errorMessage && (
            <div className="flex items-start justify-between gap-3 border-2 border-brick bg-panel p-3.5">
              <div className="flex items-start gap-2.5">
                <span className="mt-0.5 h-5 w-1.5 shrink-0 bg-brick" aria-hidden="true" />
                <div>
                  <strong className="block text-small font-extrabold text-brick">Gagal memproses</strong>
                  <span className="text-small text-ink">{errorMessage}</span>
                </div>
              </div>
              <button
                type="button"
                onClick={() => setErrorMessage(null)}
                className="shrink-0 border-2 border-brick px-2 py-0.5 text-micro font-bold text-brick transition-colors hover:bg-brick hover:text-panel"
              >
                Tutup
              </button>
            </div>
          )}
        </div>

        {/* Tab 0: Landing Page & Download APK */}
        {activeTab === 'landing' && (
          <LandingPage
            onStartScan={() => setActiveTab('scanner')}
            onViewClasses={() => setActiveTab('classes')}
            onViewRewards={() => setActiveTab('rewards')}
            backendStatus={backendStatus}
          />
        )}

        {/* Tab 1: Scanner & Klasifikasi */}
        {activeTab === 'scanner' && (
          <div className="space-y-6">
            <ImageUploader onClassify={handleClassify} isLoading={isLoading} />

            {predictionResult && (
              <div ref={resultRef} className="scroll-mt-24">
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

        {/* Tab 3: Panduan 12 Kelas Sampah */}
        {activeTab === 'classes' && <ClassGuide />}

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

      <AuthModal
        isOpen={isAuthModalOpen}
        onClose={() => setIsAuthModalOpen(false)}
        onAuthSuccess={handleAuthSuccess}
      />

      <footer className="mt-8 border-t-2 border-ink">
        <div className="mx-auto flex w-full max-w-6xl flex-col items-start justify-between gap-2 px-4 py-6 text-micro text-ink-soft sm:flex-row sm:items-center sm:px-6 lg:px-8">
          <span className="font-semibold">
            WasteAI, klasifikasi sampah dengan TensorFlow, FastAPI, dan React.
          </span>
          <span className="font-semibold">Proyek tugas besar, 2026.</span>
        </div>
      </footer>
    </div>
  );
}
